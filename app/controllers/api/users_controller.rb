module Api
  class UsersController < Api::ApplicationController
    before_action :set_user, only: [:show, :update, :destroy]

    # GET /api/users
    def index
      @users = User.all.includes(:role)
      render json: @users.as_json(include: { role: { only: [:id, :name] } })
    end

    # GET /api/users/1
    def show
      render json: @user.as_json(include: { role: { only: [:id, :name] } })
    end

    # POST /api/users
    def create
      @user = User.new(user_params)

      if @user.save
        render json: @user.as_json(include: { role: { only: [:id, :name] } }), status: :created
      else
        render json: @user.errors, status: :unprocessable_entity
      end
    end

    # PATCH/PUT /api/users/1
    def update
      if @user.update(user_params)
        render json: @user.as_json(include: { role: { only: [:id, :name] } })
      else
        render json: @user.errors, status: :unprocessable_entity
      end
    end

    # DELETE /api/users/1
    def destroy
      @user.destroy!
      head :no_content
    end

    private

    def set_user
      @user = User.find(params[:id])
    end

    def user_params
      params.require(:user).permit(:name, :email, :role_id)
    end
  end
end

