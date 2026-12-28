import Map "mo:core/Map";
import List "mo:core/List";
import Text "mo:core/Text";
import ProfileTypes "../types/profile";
import Time "mo:core/Time";

module {
  public type QrEntry = ProfileTypes.QrEntry;
  public type StylePreset = ProfileTypes.StylePreset;
  public type UserId = ProfileTypes.UserId;

  // ── QR entry helpers ────────────────────────────────────────────────────────

  public func getEntries(
    entries : Map.Map<UserId, List.List<QrEntry>>,
    userId : UserId,
  ) : [QrEntry] {
    switch (entries.get(userId)) {
      case (?list) { list.toArray() };
      case null { [] };
    };
  };

  /// Returns the QrEntry for the given shareId if it exists in the shareIdMap.
  public func getEntryByShareId(
    shareIdMap : Map.Map<Text, QrEntry>,
    shareId : Text,
  ) : ?QrEntry {
    shareIdMap.get(shareId);
  };

  /// Creates a new QrEntry, adds it to `entries` and `shareIdMap`, returns the entry.
  public func addEntry(
    entries : Map.Map<UserId, List.List<QrEntry>>,
    shareIdMap : Map.Map<Text, QrEntry>,
    nextId : Nat,
    userId : UserId,
    url : Text,
    notes : Text,
    compositeImage : ?Text,
  ) : (QrEntry, Nat) {
    let id = nextId.toText();
    let shareId = "s" # id;
    let truncNotes = if (notes.size() > 100) {
      Text.fromIter(notes.toIter().take(100))
    } else { notes };
    let entry : QrEntry = {
      id;
      shareId;
      userId;
      url;
      generatedAt = Time.now();
      notes = truncNotes;
      compositeImage;
    };
    // Write to primary store
    switch (entries.get(userId)) {
      case (?list) { list.add(entry) };
      case null {
        let list = List.empty<QrEntry>();
        list.add(entry);
        entries.add(userId, list);
      };
    };
    // Write to share lookup
    shareIdMap.add(shareId, entry);
    (entry, nextId + 1);
  };

  /// Removes the entry from both `entries` and `shareIdMap`.
  public func deleteEntry(
    entries : Map.Map<UserId, List.List<QrEntry>>,
    shareIdMap : Map.Map<Text, QrEntry>,
    userId : UserId,
    entryId : Text,
  ) : Bool {
    switch (entries.get(userId)) {
      case (?list) {
        let before = list.size();
        let filtered = list.filter(func(e) { e.id != entryId });
        if (filtered.size() < before) {
          entries.add(userId, filtered);
          // Remove the share entry directly — shareId is always "s" # entryId
          shareIdMap.remove("s" # entryId);
          true
        } else { false };
      };
      case null { false };
    };
  };

  // ── Style preset helpers ─────────────────────────────────────────────────────

  public func getPresets(
    presets : Map.Map<UserId, List.List<StylePreset>>,
    userId : UserId,
  ) : [StylePreset] {
    switch (presets.get(userId)) {
      case (?list) { list.toArray() };
      case null { [] };
    };
  };

  public func savePreset(
    presets : Map.Map<UserId, List.List<StylePreset>>,
    nextId : Nat,
    userId : UserId,
    name : Text,
    dotColor : Text,
    bgColor : Text,
    logoData : ?Text,
  ) : (StylePreset, Nat) {
    let id = "p" # nextId.toText();
    let preset : StylePreset = { id; userId; name; dotColor; bgColor; logoData };
    switch (presets.get(userId)) {
      case (?list) { list.add(preset) };
      case null {
        let list = List.empty<StylePreset>();
        list.add(preset);
        presets.add(userId, list);
      };
    };
    (preset, nextId + 1);
  };

  public func deletePreset(
    presets : Map.Map<UserId, List.List<StylePreset>>,
    userId : UserId,
    presetId : Text,
  ) : Bool {
    switch (presets.get(userId)) {
      case (?list) {
        let before = list.size();
        let filtered = list.filter(func(p) { p.id != presetId });
        if (filtered.size() < before) {
          presets.add(userId, filtered);
          true
        } else { false };
      };
      case null { false };
    };
  };
};
