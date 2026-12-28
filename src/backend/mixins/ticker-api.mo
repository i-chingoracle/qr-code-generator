import List "mo:core/List";
import Principal "mo:core/Principal";
import TickerLib "../lib/ticker";

mixin (
  tickerMessages : List.List<TickerLib.TickerMessage>,
  getNextTickerId : () -> Nat,
  setNextTickerId : (Nat) -> (),
  getAdmin : () -> ?Principal,
) {
  /// Public query — returns all ticker messages.
  public query func getTickerMessages() : async [TickerLib.TickerMessage] {
    TickerLib.getMessages(tickerMessages);
  };

  /// Admin only — adds a ticker message (max 5).
  public shared ({ caller }) func addTickerMessage(message : Text) : async { #ok : TickerLib.TickerMessage; #err : Text } {
    switch (getAdmin()) {
      case (?admin) { if (not Principal.equal(caller, admin)) return #err("Unauthorized") };
      case null { return #err("No admin set") };
    };
    let currentId = getNextTickerId();
    let (result, newId) = TickerLib.addMessage(tickerMessages, currentId, message);
    switch (result) {
      case (?msg) { setNextTickerId(newId); #ok(msg) };
      case null {
        if (tickerMessages.size() >= 5) #err("Maximum 5 ticker messages allowed")
        else #err("Message exceeds 150 character limit");
      };
    };
  };

  /// Admin only — updates an existing ticker message by id.
  public shared ({ caller }) func updateTickerMessage(id : Text, message : Text) : async { #ok; #err : Text } {
    switch (getAdmin()) {
      case (?admin) { if (not Principal.equal(caller, admin)) return #err("Unauthorized") };
      case null { return #err("No admin set") };
    };
    if (message.size() > 150) { return #err("Message exceeds 150 character limit") };
    if (TickerLib.updateMessage(tickerMessages, id, message)) { #ok } else { #err("Ticker message not found") };
  };

  /// Admin only — deletes a ticker message by id.
  public shared ({ caller }) func deleteTickerMessage(id : Text) : async Bool {
    switch (getAdmin()) {
      case (?admin) { if (not Principal.equal(caller, admin)) return false };
      case null { return false };
    };
    TickerLib.deleteMessage(tickerMessages, id);
  };
};
