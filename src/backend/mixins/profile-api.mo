import Map "mo:core/Map";
import List "mo:core/List";
import ProfileTypes "../types/profile";
import ProfileLib "../lib/profile";

mixin (
  qrEntries : Map.Map<ProfileTypes.UserId, List.List<ProfileLib.QrEntry>>,
  shareIdMap : Map.Map<Text, ProfileLib.QrEntry>,
  getNextEntryId : () -> Nat,
  setNextEntryId : (Nat) -> (),
  stylePresets : Map.Map<ProfileTypes.UserId, List.List<ProfileLib.StylePreset>>,
  getNextPresetId : () -> Nat,
  setNextPresetId : (Nat) -> (),
) {
  public shared query ({ caller }) func getMyQrEntries() : async [ProfileLib.QrEntry] {
    ProfileLib.getEntries(qrEntries, caller);
  };

  public shared ({ caller }) func saveQrEntry(url : Text, notes : Text, compositeImage : ?Text) : async ProfileLib.QrEntry {
    let currentId = getNextEntryId();
    let (entry, nextId) = ProfileLib.addEntry(qrEntries, shareIdMap, currentId, caller, url, notes, compositeImage);
    setNextEntryId(nextId);
    entry;
  };

  public shared ({ caller }) func deleteQrEntry(entryId : Text) : async Bool {
    ProfileLib.deleteEntry(qrEntries, shareIdMap, caller, entryId);
  };

  public shared query ({ caller }) func getStylePresets() : async [ProfileLib.StylePreset] {
    ProfileLib.getPresets(stylePresets, caller);
  };

  public shared ({ caller }) func saveStylePreset(name : Text, dotColor : Text, bgColor : Text, logoData : ?Text) : async ProfileLib.StylePreset {
    let currentId = getNextPresetId();
    let (preset, nextId) = ProfileLib.savePreset(stylePresets, currentId, caller, name, dotColor, bgColor, logoData);
    setNextPresetId(nextId);
    preset;
  };

  public shared ({ caller }) func deleteStylePreset(id : Text) : async Bool {
    ProfileLib.deletePreset(stylePresets, caller, id);
  };
};
