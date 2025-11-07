json.extract! shift, :id, :start_time, :end_time, :location_id, :created_at, :updated_at
json.location_name shift.location&.name
json.url shift_url(shift, format: :json)
