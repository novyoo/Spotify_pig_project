-- Script 1: Load and Explore Spotify Dataset
-- Load the dataset from local filesystem
raw_data = LOAD '/home/spotify.csv'
    USING PigStorage(',')
    AS (
        row_num:int,
        track_id:chararray,
        artists:chararray,
        album_name:chararray,
        track_name:chararray,
        popularity:int,
        duration_ms:long,
        explicit:chararray,
        danceability:float,
        energy:float,
        key:int,
        loudness:float,
        mode:int,
        speechiness:float,
        acousticness:float,
        instrumentalness:float,
        liveness:float,
        valence:float,
        tempo:float,
        time_signature:int,
        track_genre:chararray
    );

-- We filter out the header by checking track_id is not the word 'track_id'
data = FILTER raw_data BY track_id != 'track_id';

-- See how many records we have
record_count = FOREACH (GROUP data ALL) GENERATE COUNT(data);
DUMP record_count;

-- Preview first 10 rows
top10 = LIMIT data 10;
DUMP top10;

-- See all unique genres
genres = FOREACH data GENERATE track_genre;
unique_genres = DISTINCT genres;
DUMP unique_genres;
