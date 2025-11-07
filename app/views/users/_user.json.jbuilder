json.extract! user, :id, :name, :email, :role_id, :created_at, :updated_at
json.role_name user.role&.name
json.url user_url(user, format: :json)
