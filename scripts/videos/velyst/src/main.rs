//! Velyst's hero loop: a Fourier series building up to a square wave,
//! each term traced in as it joins.
//!
//!   fourier <out dir> [--stills 1.5,3]
//!
//! Renders headlessly, a PNG per frame at 60 fps.

use core::time::Duration;

use bevy::app::ScheduleRunnerPlugin;
use bevy::camera::RenderTarget;
use bevy::prelude::*;
use bevy::render::render_resource::{PipelineCache, TextureFormat};
use bevy::render::view::screenshot::{Screenshot, ScreenshotCaptured, save_to_disk};
use bevy::render::{MainWorld, RenderApp};
use bevy::window::{ExitCondition, WindowResolution};
use bevy_motiongfx::BevyMotionGfxPlugin;
use bevy_motiongfx::prelude::ease;
use velyst_motiongfx::prelude::*;
use velyst_motiongfx::velyst::VelystPlugin;
use velyst_motiongfx::velyst::bevy_vello::VelloPlugin;
use velyst_motiongfx::velyst::bevy_vello::prelude::*;
use velyst_motiongfx::velyst::kanva::Kanva;

const SIZE: UVec2 = UVec2::new(1920, 1200);
const FPS: f32 = 60.0;
const BASE0: &str = "09090a";

const LOOP: f32 = 9.2;
/// When the first term (0, with the rest of the equation) starts, and
/// how far apart the terms are.
const IN_AT: f32 = 0.2;
const IN_EVERY: f32 = 0.95;
const IN_FOR: f32 = 1.3;
/// The same for leaving, last term first.
const OUT_AT: f32 = 6.7;
const OUT_EVERY: f32 = 0.38;
const OUT_FOR: f32 = 0.8;

/// How far term `k` (0 to 4) has come in, at `t` seconds into the loop.
fn term(k: usize, t: f32) -> f32 {
    let come = (t - IN_AT - k as f32 * IN_EVERY) / IN_FOR;
    let go = (t - OUT_AT - (4 - k) as f32 * OUT_EVERY) / OUT_FOR;
    ease::sine::ease_in_out(come.clamp(0.0, 1.0)) - ease::sine::ease_in_out(go.clamp(0.0, 1.0))
}

typst_func!(
    "main",
    #[derive(Default, Clone)]
    struct MainFunc {},
    positional_args {
        t: f64,
        a1: f64,
        a2: f64,
        a3: f64,
        a4: f64
    }
);

/// A traced part of term `.0`, which starts once the term is `.1` in.
#[derive(Component)]
struct Traced(usize, f32);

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
    let out = args.get(1).expect("usage: fourier <out dir> [--stills s,s]").clone();
    let mut frames: Vec<u32> = match args.iter().position(|a| a == "--stills") {
        Some(i) => args[i + 1].split(',').map(|s| (s.parse::<f32>().unwrap() * FPS) as u32).collect(),
        None => (0..(LOOP * FPS) as u32).collect(),
    };
    frames.reverse();
    std::fs::create_dir_all(&out).unwrap();

    let mut app = App::new();
    app.add_plugins((
        DefaultPlugins
            .set(AssetPlugin { file_path: concat!(env!("CARGO_MANIFEST_DIR"), "/assets").into(), ..default() })
            .set(WindowPlugin {
                // Never shown, but bevy_vello sizes its canvas from it.
                primary_window: Some(Window {
                    resolution: WindowResolution::new(SIZE.x, SIZE.y).with_scale_factor_override(1.0),
                    ..default()
                }),
                exit_condition: ExitCondition::DontExit,
                ..default()
            })
            .disable::<bevy::winit::WinitPlugin>(),
        ScheduleRunnerPlugin::run_loop(Duration::ZERO),
        VelloPlugin::default(),
        BevyMotionGfxPlugin,
        VelystPlugin,
        VelystMotionGfxPlugin,
    ))
    .register_typst_func::<MainFunc>()
    .insert_resource(ClearColor(Srgba::hex(BASE0).unwrap().into()))
    .insert_resource(Out(out))
    .insert_resource(Frames(frames))
    .init_resource::<Idle>()
    .init_resource::<InFlight>()
    .init_resource::<Settle>()
    .add_systems(Startup, setup)
    .add_systems(Update, capture);
    app.sub_app_mut(RenderApp).add_systems(
        ExtractSchedule,
        |mut main: ResMut<MainWorld>, cache: Res<PipelineCache>| {
            main.resource_mut::<Idle>().0 = cache.waiting_pipelines().count() == 0;
        },
    );
    app.run();
}

/// Fades a glyph's outline away as its fill comes in, so the text ends
/// at its true weight.
fn outline_out(kanva: &mut Kanva, path: usize, t: f32) {
    let stroke = kanva.get_path(path).and_then(|p| p.stroke).and_then(|s| kanva.get_stroke(s)).cloned();
    let faded = stroke.map(|mut s| {
        s.brush = s.brush.multiply_alpha(1.0 - t);
        s
    });
    kanva.mod_path(path).stroke(faded);
}

fn setup(mut commands: Commands, mut images: ResMut<Assets<Image>>, assets: Res<AssetServer>) {
    let target = images.add(Image::new_target_texture(SIZE.x, SIZE.y, TextureFormat::Rgba8UnormSrgb, None));
    commands.spawn((Camera2d, VelloView, RenderTarget::from(target.clone())));
    commands.insert_resource(Target(target));

    let scene = commands
        .spawn((
            VelystFunc::new(assets.load("typst/fourier.typ"), MainFunc::default()),
            WorldScene::default().with_anchor(Vec2::splat(0.5)),
            VelystKanva::default(),
            // Typeset for 960x600.
            Transform::from_scale(Vec3::splat(2.0)),
        ))
        .id();

    // Text is written in; curves are drawn.
    for (k, start, end) in [
        (0, "t0-start", "t0-end"),
        (0, "p-start", "p-end"),
        (1, "t1-start", "t1-end"),
        (2, "t2-start", "t2-end"),
        (3, "t3-start", "t3-end"),
        (4, "t4-start", "t4-end"),
    ] {
        let mut write = KanvaAnim::trace_fade(0.45, 0.6);
        write.phases.push(KanvaPhase::new(outline_out, 0.6, 1.0));
        // The bracket closes last.
        let from = if start == "p-start" { 0.5 } else { 0.0 };
        commands.spawn((Traced(k, from), KanvaGroup::wrap(start, end).with_target(scene), write));
    }
    for (k, start, end) in [
        (0, "sum-start", "sum-end"),
        (0, "c0-start", "c0-end"),
        (1, "c1-start", "c1-end"),
        (2, "c2-start", "c2-end"),
        (3, "c3-start", "c3-end"),
        (4, "c4-start", "c4-end"),
    ] {
        commands.spawn((Traced(k, 0.0), KanvaGroup::wrap(start, end).with_target(scene), KanvaAnim::trace(1.0)));
    }
}

/// One loop frame per capture, at most two readbacks at a time.
#[allow(clippy::too_many_arguments)]
fn capture(
    mut commands: Commands,
    scene: Single<(&mut VelystFunc<MainFunc>, Has<VelystSourceReady>)>,
    mut traced: Query<(&Traced, &mut KanvaAnim)>,
    target: Res<Target>,
    out: Res<Out>,
    idle: Res<Idle>,
    mut settle: ResMut<Settle>,
    mut frames: ResMut<Frames>,
    mut in_flight: ResMut<InFlight>,
    mut done: Local<u32>,
    mut exit: MessageWriter<AppExit>,
) {
    let (mut func, ready) = scene.into_inner();
    let mut show = |t: f32| {
        let a = [1, 2, 3, 4].map(|k| term(k, t) as f64);
        func.data = MainFunc { t: t as f64, a1: a[0], a2: a[1], a3: a[2], a4: a[3] };
        for (tr, mut anim) in &mut traced {
            anim.t = ((term(tr.0, t) - tr.1) / (1.0 - tr.1)).max(0.0);
        }
    };
    if settle.0 < 60 {
        show(5.0);
        settle.0 = if idle.0 && ready { settle.0 + 1 } else { 0 };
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
    show(frame as f32 / FPS);
    in_flight.0 += 1;
    commands
        .spawn(Screenshot::image(target.0.clone()))
        .observe(save_to_disk(format!("{}/frame_{frame:05}.png", out.0)))
        .observe(|_: On<ScreenshotCaptured>, mut n: ResMut<InFlight>| n.0 -= 1);
}
