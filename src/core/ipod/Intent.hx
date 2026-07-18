package core.ipod;

import core.ipod.Model;
import core.ipod.Presets;

/**
	The reducer's input alphabet — a port of the reference
	`IpodWorkbenchAction` union (`ipod-state/update.ts`), minus the studio
	(`/3d` lighting) and now-playing-layout actions, which belong to deferred
	proposals.

	A pure `Intent` ADT: the shell dispatches these; `Reducer.reduce` consumes
	them exhaustively. Side effects (sound, storage, timers) are the shell's job,
	keyed off the intent — never performed in the reducer.
**/
enum Intent {
	// ── Metadata edits ──────────────────────────────────────────────
	UpdateTitle(value:String);
	UpdateArtist(value:String);
	UpdateAlbum(value:String);
	UpdateArtwork(value:String);
	UpdateCurrentTime(value:Int);
	UpdateDuration(value:Int);
	UpdateRating(value:Int);
	UpdateTrackNumber(value:Int);
	UpdateTotalTracks(value:Int);

	// ── Presentation / theming ──────────────────────────────────────
	SetViewMode(value:ViewMode);
	SetSkinColor(value:String);
	SetBgColor(value:String);
	SetRingColor(value:String);
	SetCenterColor(value:String);
	SetBackColor(value:String);
	SetEdgeColor(value:String);
	SetBezelColor(value:String);
	SaveCustomColor(target:ColorTarget, hex:String);
	SetHardwarePreset(id:HardwarePresetId);

	// ── Interaction / OS ────────────────────────────────────────────
	SetInteractionModel(model:InteractionModel);
	SetOsScreen(screen:OsScreen);
	SetOsMenuIndex(index:Int);
	CycleOsMenu(direction:Int, total:Int);
	SetOsOriginalMenuSplit(value:Float);
	SetOsNowPlayingEditable(value:Bool);
	ToggleOsNowPlayingEditable;

	// ── Playback / selection ────────────────────────────────────────
	SetSelectionKind(kind:SelectionKind);
	SetRangeStartTime(value:Null<Int>);
	SetRangeEndTime(value:Null<Int>);
	SetIsPlaying(value:Bool);
	ToggleIsPlaying;

	/** The 1 s simulated-playback tick: advance currentTime, wrapping at end. **/
	Tick;

	// ── Battery ─────────────────────────────────────────────────────
	SetBatteryLevel(value:Float);
	SetBatteryMode(mode:BatteryMode);

	// ── Whole-model ─────────────────────────────────────────────────
	RestoreModel(model:WorkbenchModel);
	ResetModel;
	ApplySongSnapshot(snapshot:SongSnapshot);
}
