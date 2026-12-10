//! MotionGfx's hero loop: a block of cubes pops in, ripples, and then
//! the same timeline plays backwards to nothing.
//!
//!   cubewave <out dir> [--stills 1.5,3]
//!
//! Renders headlessly, a PNG per frame at 60 fps.

use core::time::Duration;

use bevy::app::ScheduleRunnerPlugin;
use bevy::camera::{Hdr, RenderTarget};
use bevy::core_pipeline::tonemapping::Tonemapping;
use bevy::light::CascadeShadowConfigBuilder;
use bevy::post_process::bloom::Bloom;
use bevy::prelude::*;
use bevy::render::render_resource::{PipelineCache, TextureFormat};
use bevy::render::view::screenshot::{Screenshot, ScreenshotCaptured, save_to_disk};
use bevy::render::{MainWorld, RenderApp};
use bevy::window::ExitCondition;
use bevy_motiongfx::BevyMotionGfxPlugin;
use bevy_motiongfx::motiongfx::track::delay;
use bevy_motiongfx::prelude::*;

const SIZE: UVec2 = UVec2::new(1920, 1200);
const FPS: f32 = 60.0;

// monokai_vox's dark palette.
const BASE0: &str = "09090a";
const CYAN: &str = "78dce8";
const PURPLE: &str = "ab9df2";
const PINK: &str = "ff6188";

const GRID: usize = 13;
const GAP: f32 = 1.22;

/// The wave's tallest crest, and how much brighter than its own colour
/// a cube gets there.
const PEAK: f32 = 1.5;
const GLOW: f32 = 1.3;

/// How long the timeline plays forward, then how long it takes to
/// rewind (seconds).
const FORWARD: f32 = 4.5;
const TURN: f32 = 0.5;
const REWIND: f32 = 2.0;
const LOOP: f32 = FORWARD + TURN + REWIND;

/// The timeline's time at `t` seconds into the loop: forward at full
/// speed, easing to a stop over `TURN`, then all the way back.
fn playhead(t: f32) -> f32 {
    if t < FORWARD {
        t
    } else if t < FORWARD + TURN {
        let u = (t - FORWARD) / TURN;
        FORWARD + TURN * (u - u * u * 0.5)
    } else {
        let u = ((t - FORWARD - TURN) / REWIND).min(1.0);
        (FORWARD + TURN * 0.5) * (1.0 - ease::sine::ease_in_out(u))
    }
}

/// A cube's own colour.
#[derive(Component)]
struct Tint(LinearRgba);

/// Orbiting camera.
#[derive(Component, Clone, Copy)]
struct Orbit {
    angle: f32,
    elevation: f32,
    radius: f32,
}

#[derive(Resource)]
struct Target(Handle<Image>);

#[derive(Resource)]
struct Out(String);

/// Loop frames still to capture, last first.
#[derive(Resource)]
struct Frames(Vec<u32>);

#[derive(Resource, Default)]
struct Idle(bool);

#[derive(Resource, Default)]
struct InFlight(u32);

#[derive(Resource, Default)]
struct Settle(u32);

fn main() {
    let args: Vec<String> = std::env::args().collect();
    let out = args.get(1).expect("usage: cubewave <out dir> [--stills s,s]").clone();
    let mut frames: Vec<u32> = match args.iter().position(|a| a == "--stills") {
        Some(i) => args[i + 1].split(',').map(|s| (s.parse::<f32>().unwrap() * FPS) as u32).collect(),
        None => (0..(LOOP * FPS) as u32).collect(),
    };
    frames.reverse();
    std::fs::create_dir_all(&out).unwrap();

    let mut app = App::new();
    app.add_plugins((
        DefaultPlugins
            .set(WindowPlugin {
                primary_window: None,
                exit_condition: ExitCondition::DontExit,
                ..default()
            })
            .disable::<bevy::winit::WinitPlugin>(),
        ScheduleRunnerPlugin::run_loop(Duration::ZERO),
        BevyMotionGfxPlugin,
    ))
    .insert_resource(ClearColor(Srgba::hex(BASE0).unwrap().into()))
    .insert_resource(Out(out))
    .insert_resource(Frames(frames))
    .init_resource::<Idle>()
    .init_resource::<InFlight>()
    .init_resource::<Settle>()
    .add_systems(Startup, setup)
    .add_systems(Update, capture)
    .add_systems(
        PostUpdate,
        (drive_glow, drive_orbit)
            .after(bevy_motiongfx::MotionGfxSystems::Sample)
            .before(bevy::transform::TransformSystems::Propagate),
    );
    app.sub_app_mut(RenderApp).add_systems(
        ExtractSchedule,
        |mut main: ResMut<MainWorld>, cache: Res<PipelineCache>| {
            main.resource_mut::<Idle>().0 = cache.waiting_pipelines().count() == 0;
        },
    );
    app.run();
}

fn setup(
    mut commands: Commands,
    mut motiongfx: ResMut<MotionGfxManager>,
    mut meshes: ResMut<Assets<Mesh>>,
    mut mats: ResMut<Assets<StandardMaterial>>,
    mut images: ResMut<Assets<Image>>,
) {
    let target = images.add(Image::new_target_texture(SIZE.x, SIZE.y, TextureFormat::Rgba8UnormSrgb, None));
    let cam = commands
        .spawn((
            Camera3d::default(),
            RenderTarget::from(target.clone()),
            Hdr,
            Msaa::Sample4,
            // The palette's colours as they are.
            Tonemapping::None,
            bevy::core_pipeline::tonemapping::DebandDither::Disabled,
            Bloom { intensity: 0.22, prefilter: bevy::post_process::bloom::BloomPrefilter { threshold: 0.95, threshold_softness: 0.3 }, composite_mode: bevy::post_process::bloom::BloomCompositeMode::Additive, ..Bloom::NATURAL },
            Projection::Perspective(PerspectiveProjection { fov: 0.5, ..default() }),
            DistanceFog {
                color: Srgba::hex(BASE0).unwrap().into(),
                falloff: FogFalloff::Linear { start: 48.0, end: 66.0 },
                ..default()
            },
            AmbientLight { color: Color::WHITE, brightness: 220.0, affects_lightmapped_meshes: true },
            Orbit { angle: -0.75, elevation: 0.85, radius: 47.0 },
            Transform::default(),
        ))
        .id();
    commands.insert_resource(Target(target));

    commands.spawn((
        DirectionalLight { illuminance: 2500.0, shadow_maps_enabled: true, ..default() },
        CascadeShadowConfigBuilder { maximum_distance: 80.0, first_cascade_far_bound: 45.0, ..default() }.build(),
        Transform::from_xyz(-5.0, 12.0, 6.0).looking_at(Vec3::ZERO, Vec3::Y),
    ));
    commands.spawn((
        Mesh3d(meshes.add(Plane3d::default().mesh().size(160.0, 160.0))),
        MeshMaterial3d(mats.add(StandardMaterial {
            base_color: Srgba::hex(BASE0).unwrap().into(),
            perceptual_roughness: 0.9,
            reflectance: 0.0,
            ..default()
        })),
        Transform::from_xyz(0.0, -2.4, 0.0),
    ));

    let (cyan, purple, pink) = (
        Oklaba::from(Srgba::hex(CYAN).unwrap()),
        Oklaba::from(Srgba::hex(PURPLE).unwrap()),
        Oklaba::from(Srgba::hex(PINK).unwrap()),
    );
    let mesh = meshes.add(Cuboid::from_length(0.96));
    let half = (GRID - 1) as f32 * 0.5;
    // Each cube with its distance from the centre, nearest first.
    let mut cubes: Vec<(Entity, f32)> = Vec::new();
    for x in 0..GRID {
        for z in 0..GRID {
            let home = Vec3::new(x as f32 - half, 0.0, z as f32 - half) * GAP;
            let u = (x + z) as f32 / (2 * GRID - 2) as f32 * 2.0;
            let c: LinearRgba =
                if u < 1.0 { cyan.mix(&purple, u) } else { purple.mix(&pink, u - 1.0) }.into();
            let e = commands
                .spawn((
                    Mesh3d(mesh.clone()),
                    MeshMaterial3d(mats.add(StandardMaterial {
                        base_color: c.into(),
                        perceptual_roughness: 0.7,
                        reflectance: 0.25,
                        ..default()
                    })),
                    Transform::from_translation(home).with_scale(Vec3::splat(1e-3)),
                    Tint(c),
                ))
                .id();
            // Ties broken by angle, so each ring fills in a sweep.
            cubes.push((e, home.length() + home.z.atan2(home.x) * 0.06));
        }
    }
    cubes.sort_by(|a, b| a.1.total_cmp(&b.1));

    let mut b = motiongfx.create_builder();

    // Pop in, one after another from the centre.
    let pops = cubes
        .iter()
        .map(|&(c, _)| {
            b.act(c, path!(Transform.scale), |_| Vec3::ONE)
                .with_ease(ease::back::ease_out)
                .play(ms(550))
        })
        .collect::<Vec<_>>()
        .ord_flow(ms(9));

    // Ripple: each cube rises and falls, later the farther out it is.
    let ripples = cubes
        .iter()
        .map(|&(c, d)| {
            let half_wave = 430;
            let heights = [1.1, -1.3, 1.5, -1.5, 1.4, -1.0, 0.0];
            let mut y = 0.0;
            let steps = heights
                .iter()
                .map(|&h| {
                    let by = h - y;
                    y = h;
                    let (ease, dur): (EaseFn, _) = (ease::sine::ease_in_out, ms(half_wave));
                    b.act(c, path!(Transform.translation.y), move |y| y + by)
                        .with_ease(ease)
                        .play(dur)
                })
                .collect::<Vec<_>>()
                .ord_chain();
            delay(ms(1150 + (d.max(0.0) * 120.0) as u64), steps)
        })
        .collect::<Vec<_>>()
        .ord_all();

    let total = s(6);
    let camera = [
        b.act(cam, path!(Orbit.angle), |a| a + 1.15).with_ease(ease::sine::ease_in_out).play(total),
        b.act(cam, path!(Orbit.elevation), |_| 0.56).with_ease(ease::sine::ease_in_out).play(total),
        b.act(cam, path!(Orbit.radius), |_| 38.0).with_ease(ease::cubic::ease_out).play(total),
    ]
    .ord_all();

    let track = [pops, ripples, camera].ord_all().compile();
    let timeline = b.compile(track);
    commands.spawn(motiongfx.add_timeline(timeline));
}

/// Lights each cube by its height: dim in a trough, and past the
/// bloom's threshold on a crest.
fn drive_glow(
    cubes: Query<(&Transform, &Tint, &MeshMaterial3d<StandardMaterial>)>,
    mut mats: ResMut<Assets<StandardMaterial>>,
) {
    for (tf, tint, mat) in &cubes {
        let Some(mut m) = mats.get_mut(&mat.0) else { continue };
        let y = tf.translation.y / PEAK;
        let c = tint.0;
        m.base_color = (c * (0.85 + y * 0.35).clamp(0.5, 1.0)).with_alpha(1.0).into();
        // Deeper than the tint, so a crest glows in its colour instead
        // of going white.
        let k = GLOW * y.clamp(0.0, 1.0).powf(1.5);
        m.emissive = LinearRgba::rgb(c.red.powf(1.6), c.green.powf(1.6), c.blue.powf(1.6)) * k;
    }
}

fn drive_orbit(mut q: Query<(&Orbit, &mut Transform)>) {
    for (o, mut tf) in &mut q {
        let dir = Vec3::new(
            o.angle.sin() * o.elevation.cos(),
            o.elevation.sin(),
            o.angle.cos() * o.elevation.cos(),
        );
        *tf = Transform::from_translation(dir * o.radius).looking_at(Vec3::new(0.0, -0.6, 0.0), Vec3::Y);
    }
}

/// One loop frame per capture, at most two readbacks at a time.
#[allow(clippy::too_many_arguments)]
fn capture(
    mut commands: Commands,
    mut motiongfx: ResMut<MotionGfxManager>,
    id: Single<&TimelineId>,
    target: Res<Target>,
    out: Res<Out>,
    idle: Res<Idle>,
    mut settle: ResMut<Settle>,
    mut frames: ResMut<Frames>,
    mut in_flight: ResMut<InFlight>,
    mut done: Local<u32>,
    mut exit: MessageWriter<AppExit>,
) {
    let timeline = motiongfx.get_timeline_mut(*id).unwrap();
    if settle.0 < 60 {
        // Everything on screen once, so nothing compiles mid-recording.
        timeline.set_target_time(Duration::from_secs_f32(3.0));
        settle.0 = if idle.0 { settle.0 + 1 } else { 0 };
        return;
    }
    if in_flight.0 >= 2 {
        return;
    }
    let Some(frame) = frames.0.pop() else {
        if in_flight.0 == 0 {
            *done += 1;
            if *done > 60 {
                exit.write(AppExit::Success);
            }
        }
        return;
    };
    timeline.set_target_time(Duration::from_secs_f32(playhead(frame as f32 / FPS)));
    in_flight.0 += 1;
    commands
        .spawn(Screenshot::image(target.0.clone()))
        .observe(save_to_disk(format!("{}/frame_{frame:05}.png", out.0)))
        .observe(|_: On<ScreenshotCaptured>, mut n: ResMut<InFlight>| n.0 -= 1);
}
