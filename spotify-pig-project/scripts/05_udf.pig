-- Script 5: UDF Demo - Track Scorer

-- Register the Python UDF
REGISTER '/home/spotify_udf.py' USING jython AS spotify_udf;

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

-- Apply UDF to score every track
scored = FOREACH data GENERATE
    artists,
    track_name,
    track_genre,
    popularity,
    danceability,
    energy,
    spotify_udf.score_track(popularity, danceability, energy) AS track_label;

-- Filter only Bangers
bangers = FILTER scored BY track_label == 'Banger';
STORE bangers INTO '/home/output_bangers' USING PigStorage(',');

-- Count how many of each label exist
grouped_labels = GROUP scored BY track_label;
label_counts = FOREACH grouped_labels GENERATE
    group AS label,
    COUNT(scored) AS count;
STORE label_counts INTO '/home/output_label_counts' USING PigStorage(',');