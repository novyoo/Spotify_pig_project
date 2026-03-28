-- Script 6: Optimization Techniques
-- This script demonstrates the same query as script 3 (top artists) but with optimizations


-- OPTIMIZATION 1: EARLY FILTERING
-- Filter BEFORE grouping so we process fewer rows
-- Unoptimized approach would load all data then group then filter
-- Here we filter first, reducing data volume early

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

-- OPTIMIZATION 2: PROJECTION PUSHDOWN
-- Only keep columns we actually need EARLY
-- Instead of carrying all 21 columns through the pipeline
-- we drop unused ones immediately after loading
projected = FOREACH data GENERATE
    artists,
    (int)popularity AS popularity,
    (float)danceability AS danceability,
    (float)energy AS energy,
    track_genre;

-- OPTIMIZATION 3: EARLY FILTER on projected data
-- Now filter AFTER projection so we're filtering fewer bytes per row
popular_only = FILTER projected BY popularity > 50;

-- OPTIMIZATION 4: COMBINE GROUPING AND AGGREGATION EFFICIENTLY
-- Group and aggregate in one pass
grouped = GROUP popular_only BY track_genre;

genre_stats = FOREACH grouped GENERATE
    group AS genre,
    COUNT(popular_only) AS track_count,
    AVG(popular_only.popularity) AS avg_popularity,
    AVG(popular_only.danceability) AS avg_danceability,
    AVG(popular_only.energy) AS avg_energy;

-- OPTIMIZATION 5: LIMIT BEFORE STORE
-- Only keep top 20 results rather than storing everything
sorted = ORDER genre_stats BY avg_popularity DESC;
top20 = LIMIT sorted 20;

STORE top20 INTO '/home/output_optimized' USING PigStorage(',');