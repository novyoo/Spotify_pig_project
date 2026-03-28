-- Load only the columns we need by position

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

-- Cast to correct types after loading everything as chararray
clean_data = FOREACH data GENERATE
    track_id,
    artists,
    track_name,
    (int)popularity AS popularity,
    (float)danceability AS danceability,
    (float)energy AS energy,
    (float)tempo AS tempo,
    track_genre;