import List "mo:core/List";
import TickerTypes "../types/ticker";

module {
  public type TickerMessage = TickerTypes.TickerMessage;

  public func getMessages(messages : List.List<TickerMessage>) : [TickerMessage] {
    messages.toArray();
  };

  /// Returns null if cap (5) reached; otherwise adds and returns the new message.
  public func addMessage(
    messages : List.List<TickerMessage>,
    nextId : Nat,
    message : Text,
  ) : (?TickerMessage, Nat) {
    if (messages.size() >= 5) return (null, nextId);
    if (message.size() > 150) return (null, nextId);
    let id = nextId.toText();
    let msg : TickerMessage = { id; message };
    messages.add(msg);
    (?msg, nextId + 1);
  };

  public func updateMessage(
    messages : List.List<TickerMessage>,
    id : Text,
    message : Text,
  ) : Bool {
    if (message.size() > 150) return false;
    switch (messages.findIndex(func(m) { m.id == id })) {
      case (?idx) {
        let existing = messages.at(idx);
        messages.put(idx, { existing with message });
        true;
      };
      case null { false };
    };
  };

  public func deleteMessage(
    messages : List.List<TickerMessage>,
    id : Text,
  ) : Bool {
    let sizeBefore = messages.size();
    let kept = messages.filter(func(m) { m.id != id });
    messages.clear();
    messages.append(kept);
    messages.size() < sizeBefore;
  };
};
