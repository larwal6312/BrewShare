/// The bloom time the pour-over timer marks when none is entered: 45 s, a
/// common middle of the usual 30–60 s.
const defaultBloomSeconds = 45;

/// Where a pour-over is: still blooming, or past the bloom and pouring.
enum PourOverPhase { bloom, pouring }

/// The phase at [elapsed] for a bloom of [bloomSeconds]. Whole seconds count,
/// so at exactly the bloom time the bloom is over.
PourOverPhase pourOverPhase(Duration elapsed, int bloomSeconds) =>
    elapsed.inSeconds < bloomSeconds
    ? PourOverPhase.bloom
    : PourOverPhase.pouring;

/// The bloom time the timer should mark: what was entered when it is a
/// sensible bloom (1 to 300 s), otherwise [defaultBloomSeconds].
int bloomTarget(int? entered) =>
    entered != null && entered >= 1 && entered <= 300
    ? entered
    : defaultBloomSeconds;
