module {
  /// A single ticker message shown in the "Thots ▶" bar.
  /// `id`      — stable opaque Text key
  /// `message` — max 150 chars, HTML-compatible
  public type TickerMessage = {
    id : Text;
    message : Text;
  };
};
