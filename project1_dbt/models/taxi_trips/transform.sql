WITH source_data AS (
    SELECT * exclude (VendorID, RatecodeID)
    FROM {{ source('tlc_taxi_trips', 'raw_yellow_tripdata') }}
),
filtered_data AS (
    SELECT *
    FROM source_data
    WHERE passenger_count > 0 AND trip_distance > 0 AND fare_amount >= 0 AND total_amount > 0 AND tpep_pickup_datetime < tpep_dropoff_datetime AND store_and_fwd_flag = 'N' AND payment_type IN (1, 2)
),
transformed_data AS (
    select
    cast(passenger_count as BIGINT) as passenger_count,
    CASE 
        WHEN payment_type = 1 THEN 'Credit Card'
        WHEN payment_type = 2 THEN 'Cash'
    END as payment_method,
    DATE_DIFF('minute', tpep_pickup_datetime, tpep_dropoff_datetime) as trip_duration_minutes,
    * EXCLUDE (passenger_count, payment_type)
    FROM filtered_data
)
SELECT *
FROM transformed_data
WHERE trip_duration_minutes > 0