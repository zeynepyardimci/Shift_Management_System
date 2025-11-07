module Api
  class AssignmentsController < Api::ApplicationController
    before_action :set_assignment, only: [:show, :update, :destroy]

    # GET /api/assignments
    def index
      @assignments = Assignment.all.includes(:user, shift: :location)
      render json: @assignments.as_json(
        include: {
          user: { only: [:id, :name, :email] },
          shift: {
            only: [:id, :start_time, :end_time],
            include: { location: { only: [:id, :name, :address] } }
          }
        }
      )
    end

    # GET /api/assignments/1
    def show
      render json: @assignment.as_json(
        include: {
          user: { only: [:id, :name, :email] },
          shift: {
            only: [:id, :start_time, :end_time],
            include: { location: { only: [:id, :name, :address] } }
          }
        }
      )
    end

    # POST /api/assignments
    def create
      @assignment = Assignment.new(assignment_params)

      if @assignment.save
        render json: @assignment.as_json(
          include: {
            user: { only: [:id, :name, :email] },
            shift: {
              only: [:id, :start_time, :end_time],
              include: { location: { only: [:id, :name, :address] } }
            }
          }
        ), status: :created
      else
        render json: @assignment.errors, status: :unprocessable_entity
      end
    end

    # PATCH/PUT /api/assignments/1
    def update
      if @assignment.update(assignment_params)
        render json: @assignment.as_json(
          include: {
            user: { only: [:id, :name, :email] },
            shift: {
              only: [:id, :start_time, :end_time],
              include: { location: { only: [:id, :name, :address] } }
            }
          }
        )
      else
        render json: @assignment.errors, status: :unprocessable_entity
      end
    end

    # DELETE /api/assignments/1
    def destroy
      @assignment.destroy!
      head :no_content
    end

    private

    def set_assignment
      @assignment = Assignment.find(params[:id])
    end

    def assignment_params
      params.require(:assignment).permit(:user_id, :shift_id, :status)
    end
  end
end

