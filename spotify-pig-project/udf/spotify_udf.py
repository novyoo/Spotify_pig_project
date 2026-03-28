# Spotify UDF: Track Scorer
# This UDF combines popularity, danceability,
# and energy into a single composite score
# returns a human-readable label

@outputSchema("track_label:chararray")
def score_track(popularity, danceability, energy):
    try:
        # Convert inputs to correct types
        pop = float(popularity) if popularity else 0.0
        dance = float(danceability) if danceability else 0.0
        eng = float(energy) if energy else 0.0

        # Composite score: weighted average
        # Popularity counts most (60%), then danceability (25%), energy (15%)
        composite = (pop / 100.0 * 0.60) + (dance * 0.25) + (eng * 0.15)

        # Label based on composite score
        if composite >= 0.75:
            return "Banger"
        elif composite >= 0.50:
            return "Solid"
        else:
            return "Skip"

    except Exception:
        return "Unknown"