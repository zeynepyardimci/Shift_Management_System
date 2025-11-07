json.extract! assignment, :id, :user_id, :shift_id, :status, :created_at, :updated_at
json.user_name assignment.user&.name
json.shift_start_time assignment.shift&.start_time
json.shift_end_time assignment.shift&.end_time
json.shift_location_name assignment.shift&.location&.name
json.url assignment_url(assignment, format: :json)
