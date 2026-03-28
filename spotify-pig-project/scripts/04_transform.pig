-- Script 4: Transforming Spotify Dataset

raw_data = LOAD '/home/spotify.csv'
    USING PigStorage(',')
    AS (
        row_num:chararray,
        track_id:chararray,
        artists:chararray,
        album_name:chararray,
        track_name:chararray,
        popularity:chararray,
        duration_ms:chararray,
        explicit:chararray,
        danceability:chararray,
        energy:chararray,
        key:chararray,
        loudness:chararray,
        mode:chararray,
        speechiness:chararray,
        acousticness:chararray,
        instrumentalness:chararray,
        liveness:chararray,
        valence:chararray,
        tempo:chararray,
        time_signature:chararray,
        track_genre:chararray
    );

-- Remove header
data = FILTER raw_data BY row_num != '' AND popularity != 'popularity';

-- Transform 1: Convert duration from milliseconds to minutes
-- Round to 2 decimal places by dividing duration_ms by 60000
transformed = FOREACH data GENERATE
    artists,
    track_name,
    track_genre,
    (int)popularity AS popularity,
    (float)danceability AS danceability,
    (float)energy AS energy,
    (long)duration_ms / 60000L AS duration_minutes,
    explicit;

-- Transform 2: Categorize energy levels into Low, Medium, High
categorized = FOREACH transformed GENERATE
    artists,
    track_name,
    track_genre,
    popularity,
    duration_minutes,
    danceability,
    energy,
    explicit,
    (energy < 0.4f ? 'Low' : (energy < 0.7f ? 'Medium' : 'High')) AS energy_category;

-- Transform 3: Categorize popularity into Hit, Average, Unknown
labeled = FOREACH categorized GENERATE
    artists,
    track_name,
    track_genre,
    popularity,
    duration_minutes,
    energy_category,
    explicit,
    (popularity >= 80 ? 'Hit' :
        (popularity >= 50 ? 'Average' : 'Unknown')) AS popularity_label;

-- Store final transformed dataset
STORE labeled INTO '/home/output_transformed' USING PigStorage(',');