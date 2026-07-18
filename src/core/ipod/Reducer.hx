package core.ipod;

import core.ipod.Model;

/**
	The pure state core: `reduce(model, intent) -> model`, total and exhaustive,
	every branch returning a normalized copy. Ported from the reference
	`ipodWorkbenchReducer` + `normalizeModel` (`ipod-state/update.ts`) and the
	XState `incrementTime` tick (`xstate/central-machine.ts`).

	No platform imports, no side effects — sound/storage/timers are the shell's
	job. Immutability: each branch clones the one slice it touches and rebuilds
	the model literal; `normalize` re-syncs `playback` from `metadata`, so a
	metadata-only edit needs no manual playback write.
**/
class Reducer {
	// ── numeric clamp helpers ───────────────────────────────────────
	static inline function imax(a:Int, b:Int):Int {
		return a > b ? a : b;
	}

	static inline function imin(a:Int, b:Int):Int {
		return a < b ? a : b;
	}

	static inline function iclamp(v:Int, lo:Int, hi:Int):Int {
		return imax(lo, imin(v, hi));
	}

	static inline function fclamp(v:Float, lo:Float, hi:Float):Float {
		return Math.max(lo, Math.min(v, hi));
	}

	/** Shallow clone of a flat slice; the copy is safe to mutate in place. **/
	static inline function clone<T>(v:T):T {
		return Reflect.copy(v);
	}

	// ── normalization (mirrors normalizeModel) ──────────────────────

	public static function clampSnapshotTime(value:Null<Int>, duration:Int):Null<Int> {
		return value == null ? null : iclamp(value, 0, duration);
	}

	static function clampSongMetadata(m:SongMetadata):SongMetadata {
		final duration = imax(Model.MIN_DURATION, m.duration);
		final totalTracks = imax(1, m.totalTracks);
		final out = clone(m);
		out.duration = duration;
		out.totalTracks = totalTracks;
		out.currentTime = iclamp(m.currentTime, 0, duration);
		out.rating = iclamp(m.rating, Model.MIN_RATING, Model.MAX_RATING);
		out.trackNumber = iclamp(m.trackNumber, 1, totalTracks);
		return out;
	}

	/**
		Clamp every model invariant. `presentation` and `savedColors` are plain
		data with no cross-field rules, so they pass through by reference.
	**/
	public static function normalize(model:WorkbenchModel):WorkbenchModel {
		final metadata = clampSongMetadata(model.metadata);
		final duration = metadata.duration;
		final currentTime = metadata.currentTime;
		final selectionKind = model.playback.selectionKind;

		final rangeStartTime = selectionKind == Range ? clampSnapshotTime(model.playback.rangeStartTime == null ? currentTime : model.playback.rangeStartTime,
			duration) : null;
		final rangeEndTime = selectionKind == Range ? clampSnapshotTime(imax(model.playback.rangeEndTime == null ? currentTime +
			15 : model.playback.rangeEndTime, rangeStartTime == null ? 0 : rangeStartTime),
			duration) : null;

		final interaction = clone(model.interaction);
		interaction.menuIndex = imax(0, model.interaction.menuIndex);
		interaction.osOriginalMenuSplit = fclamp(model.interaction.osOriginalMenuSplit, Model.MIN_MENU_SPLIT, Model.MAX_MENU_SPLIT);
		interaction.batteryLevel = fclamp(model.interaction.batteryLevel, 0, 1);

		return {
			metadata: metadata,
			playback: {
				currentTime: currentTime,
				duration: duration,
				selectionKind: selectionKind,
				rangeStartTime: rangeStartTime,
				rangeEndTime: rangeEndTime,
			},
			presentation: model.presentation,
			interaction: interaction,
			savedColors: model.savedColors,
		};
	}

	// ── saved-color history ─────────────────────────────────────────

	/** Prepend `hex`, de-duplicate, cap at MAX_SAVED_COLORS. **/
	public static function pushSavedColor(history:SavedColorHistory, target:ColorTarget, hex:String):SavedColorHistory {
		final current = switch (target) {
			case Case: history.case_;
			case Bg: history.bg;
			case Ring: history.ring;
			case Center: history.center;
		};
		final deduped = [hex];
		for (c in current) {
			if (c != hex) {
				deduped.push(c);
			}
		}
		final capped = deduped.length > Model.MAX_SAVED_COLORS ? deduped.slice(0, Model.MAX_SAVED_COLORS) : deduped;
		final out = clone(history);
		switch (target) {
			case Case:
				out.case_ = capped;
			case Bg:
				out.bg = capped;
			case Ring:
				out.ring = capped;
			case Center:
				out.center = capped;
		}
		return out;
	}

	// ── snapshot transforms (pure; storage I/O is Phase 7) ──────────

	public static function buildPersistedUiState(model:WorkbenchModel):UiState {
		return {
			skinColor: model.presentation.skinColor,
			bgColor: model.presentation.bgColor,
			ringColor: model.presentation.ringColor,
			centerColor: model.presentation.centerColor,
			backColor: model.presentation.backColor,
			edgeColor: model.presentation.edgeColor,
			bezelColor: model.presentation.bezelColor,
			viewMode: model.presentation.viewMode,
			hardwarePreset: model.presentation.hardwarePreset,
			interactionModel: model.interaction.interactionModel,
			selectionKind: model.playback.selectionKind,
			rangeStartTime: model.playback.rangeStartTime,
			rangeEndTime: model.playback.rangeEndTime,
			osScreen: model.interaction.osScreen,
			menuIndex: model.interaction.menuIndex,
			osOriginalMenuSplit: model.interaction.osOriginalMenuSplit,
			isPlaying: model.interaction.isPlaying,
			batteryLevel: model.interaction.batteryLevel,
			batteryMode: model.interaction.batteryMode,
		};
	}

	public static function buildSongSnapshot(model:WorkbenchModel):SongSnapshot {
		final n = normalize(model);
		return {
			schemaVersion: Model.SONG_SNAPSHOT_SCHEMA_VERSION,
			metadata: n.metadata,
			ui: buildPersistedUiState(n),
			playback: n.playback,
		};
	}

	public static function applySongSnapshotToModel(current:WorkbenchModel, s:SongSnapshot):WorkbenchModel {
		final meta = clone(s.metadata);
		meta.currentTime = s.playback.currentTime;
		meta.duration = s.playback.duration;
		return normalize({
			metadata: meta,
			playback: s.playback,
			presentation: {
				skinColor: s.ui.skinColor,
				bgColor: s.ui.bgColor,
				ringColor: s.ui.ringColor,
				centerColor: s.ui.centerColor,
				backColor: s.ui.backColor,
				edgeColor: s.ui.edgeColor,
				bezelColor: s.ui.bezelColor,
				viewMode: s.ui.viewMode,
				hardwarePreset: s.ui.hardwarePreset,
			},
			interaction: {
				interactionModel: s.ui.interactionModel,
				osScreen: s.ui.osScreen,
				menuIndex: s.ui.menuIndex,
				osOriginalMenuSplit: s.ui.osOriginalMenuSplit,
				isNowPlayingEditable: false,
				isPlaying: s.ui.isPlaying,
				batteryLevel: s.ui.batteryLevel,
				batteryMode: s.ui.batteryMode,
			},
			// Colour history is editor chrome, not part of a song — keep the live set.
			savedColors: current.savedColors,
		});
	}

	// ── model-rebuild helpers ───────────────────────────────────────

	static inline function withMetadata(m:WorkbenchModel, metadata:SongMetadata):WorkbenchModel {
		return normalize({
			metadata: metadata,
			playback: m.playback,
			presentation: m.presentation,
			interaction: m.interaction,
			savedColors: m.savedColors
		});
	}

	static inline function withPresentation(m:WorkbenchModel, presentation:PresentationState):WorkbenchModel {
		return normalize({
			metadata: m.metadata,
			playback: m.playback,
			presentation: presentation,
			interaction: m.interaction,
			savedColors: m.savedColors
		});
	}

	static inline function withInteraction(m:WorkbenchModel, interaction:InteractionState):WorkbenchModel {
		return normalize({
			metadata: m.metadata,
			playback: m.playback,
			presentation: m.presentation,
			interaction: interaction,
			savedColors: m.savedColors
		});
	}

	static inline function withPlayback(m:WorkbenchModel, playback:PlaybackSnapshot):WorkbenchModel {
		return normalize({
			metadata: m.metadata,
			playback: playback,
			presentation: m.presentation,
			interaction: m.interaction,
			savedColors: m.savedColors
		});
	}

	// ── the reducer ─────────────────────────────────────────────────

	public static function reduce(state:WorkbenchModel, intent:Intent):WorkbenchModel {
		return switch (intent) {
			case UpdateTitle(v):
				final meta = clone(state.metadata);
				meta.title = v;
				withMetadata(state, meta);
			case UpdateArtist(v):
				final meta = clone(state.metadata);
				meta.artist = v;
				withMetadata(state, meta);
			case UpdateAlbum(v):
				final meta = clone(state.metadata);
				meta.album = v;
				withMetadata(state, meta);
			case UpdateArtwork(v):
				final meta = clone(state.metadata);
				meta.artwork = v;
				withMetadata(state, meta);
			case UpdateCurrentTime(v):
				final meta = clone(state.metadata);
				meta.currentTime = v;
				withMetadata(state, meta);
			case UpdateDuration(v):
				final meta = clone(state.metadata);
				meta.duration = v;
				withMetadata(state, meta);
			case UpdateRating(v):
				final meta = clone(state.metadata);
				meta.rating = v;
				withMetadata(state, meta);
			case UpdateTrackNumber(v):
				final meta = clone(state.metadata);
				meta.trackNumber = v;
				withMetadata(state, meta);
			case UpdateTotalTracks(v):
				final meta = clone(state.metadata);
				meta.totalTracks = v;
				withMetadata(state, meta);

			case SetViewMode(v):
				final p = clone(state.presentation);
				p.viewMode = v;
				withPresentation(state, p);
			case SetSkinColor(v):
				final p = clone(state.presentation);
				p.skinColor = v;
				withPresentation(state, p);
			case SetBgColor(v):
				final p = clone(state.presentation);
				p.bgColor = v;
				withPresentation(state, p);
			case SetRingColor(v):
				final p = clone(state.presentation);
				p.ringColor = v;
				withPresentation(state, p);
			case SetCenterColor(v):
				final p = clone(state.presentation);
				p.centerColor = v;
				withPresentation(state, p);
			case SetBackColor(v):
				final p = clone(state.presentation);
				p.backColor = v;
				withPresentation(state, p);
			case SetEdgeColor(v):
				final p = clone(state.presentation);
				p.edgeColor = v;
				withPresentation(state, p);
			case SetBezelColor(v):
				final p = clone(state.presentation);
				p.bezelColor = v;
				withPresentation(state, p);
			case SetHardwarePreset(id):
				final preset = Presets.get(id);
				final p = clone(state.presentation);
				p.hardwarePreset = id;
				p.skinColor = preset.defaultShellColor;
				p.bgColor = preset.defaultBackdropColor;
				// Reference clears wheel colours on preset switch so the renderer
				// re-derives them from the new case (curated overrides apply only
				// at first load).
				p.ringColor = "";
				p.centerColor = "";
				p.backColor = Model.DEFAULT_BACK_COLOR;
				p.edgeColor = Model.DEFAULT_BACK_COLOR;
				p.bezelColor = Model.DEFAULT_BEZEL_COLOR;
				withPresentation(state, p);
			case SaveCustomColor(target, hex):
				normalize({
					metadata: state.metadata,
					playback: state.playback,
					presentation: state.presentation,
					interaction: state.interaction,
					savedColors: pushSavedColor(state.savedColors, target, hex),
				});

			case SetInteractionModel(model):
				final ia = clone(state.interaction);
				ia.interactionModel = model;
				ia.osScreen = model == Direct ? NowPlaying : Menu;
				ia.isNowPlayingEditable = false;
				ia.isPlaying = false;
				withInteraction(state, ia);
			case SetOsScreen(screen):
				final ia = clone(state.interaction);
				ia.osScreen = screen;
				withInteraction(state, ia);
			case SetOsMenuIndex(index):
				final ia = clone(state.interaction);
				ia.menuIndex = index;
				withInteraction(state, ia);
			case CycleOsMenu(direction, total):
				final t = imax(1, total);
				final ia = clone(state.interaction);
				ia.menuIndex = ((state.interaction.menuIndex + direction) % t + t) % t;
				withInteraction(state, ia);
			case SetOsOriginalMenuSplit(v):
				final ia = clone(state.interaction);
				ia.osOriginalMenuSplit = v;
				withInteraction(state, ia);
			case SetOsNowPlayingEditable(v):
				final ia = clone(state.interaction);
				ia.isNowPlayingEditable = v;
				withInteraction(state, ia);
			case ToggleOsNowPlayingEditable:
				final ia = clone(state.interaction);
				ia.isNowPlayingEditable = !state.interaction.isNowPlayingEditable;
				withInteraction(state, ia);

			case SetSelectionKind(kind):
				final pb = clone(state.playback);
				pb.selectionKind = kind;
				pb.rangeStartTime = kind == Range ? (state.playback.rangeStartTime == null ? state.metadata.currentTime : state.playback.rangeStartTime) : null;
				pb.rangeEndTime = kind == Range ? (state.playback.rangeEndTime == null ? imin(state.metadata.duration,
					state.metadata.currentTime + 15) : state.playback.rangeEndTime) : null;
				withPlayback(state, pb);
			case SetRangeStartTime(v):
				final pb = clone(state.playback);
				pb.rangeStartTime = v;
				withPlayback(state, pb);
			case SetRangeEndTime(v):
				final pb = clone(state.playback);
				pb.rangeEndTime = v;
				withPlayback(state, pb);
			case SetIsPlaying(v):
				final ia = clone(state.interaction);
				ia.isPlaying = v;
				withInteraction(state, ia);
			case ToggleIsPlaying:
				final ia = clone(state.interaction);
				ia.isPlaying = !state.interaction.isPlaying;
				withInteraction(state, ia);
			case Tick:
				final meta = clone(state.metadata);
				meta.currentTime = (state.metadata.currentTime + 1) % (state.metadata.duration + 1);
				withMetadata(state, meta);

			case SetBatteryLevel(v):
				final ia = clone(state.interaction);
				ia.batteryLevel = v;
				withInteraction(state, ia);
			case SetBatteryMode(mode):
				final ia = clone(state.interaction);
				ia.batteryMode = mode;
				withInteraction(state, ia);

			case RestoreModel(model):
				normalize(model);
			case ResetModel:
				Model.createInitial();
			case ApplySongSnapshot(snapshot):
				applySongSnapshotToModel(state, snapshot);
		}
	}
}
