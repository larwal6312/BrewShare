/// How long deleted data is kept before it is removed for good.
///
/// Undo only lasts seconds. The rest is a safety margin, and later the window
/// in which a deletion can still be told to a server. Don't shorten it below
/// the time sync needs without checking that.
const deletedDataRetention = Duration(days: 30);
