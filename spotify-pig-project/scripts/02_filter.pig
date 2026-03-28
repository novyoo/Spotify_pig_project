-- Script 2: Filtering Spotify Dataset

-- Load data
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

-- Remove header
data = FILTER raw_data BY track_id != 'track_id';

-- Filter 1: Only popular tracks (popularity > 75)
popular_tracks = FILTER data BY popularity > 75;
STORE popular_tracks INTO '/home/output_popular' USING PigStorage(',');

-- Filter 2: Only explicit tracks
explicit_tracks = FILTER data BY explicit == 'True';
STORE explicit_tracks INTO '/home/output_explicit' USING PigStorage(',');

-- Filter 3: High energy AND high danceability (energy > 0.8 AND danceability > 0.8)
high_energy_danceable = FILTER data BY energy > 0.8f AND danceability > 0.8f;
STORE high_energy_danceable INTO '/home/output_high_energy_danceable' USING PigStorage(',');

-- Filter 4: Only pop genre tracks
pop_tracks = FILTER data BY track_genre == 'pop';
STORE pop_tracks INTO '/home/output_pop' USING PigStorage(',');