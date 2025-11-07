module Api
  class ShiftsController < Api::ApplicationController
    before_action :set_shift, only: [:show, :update, :destroy]

    # GET /api/shifts
    def index
      @shifts = Shift.all.includes(:location)
      render json: @shifts.as_json(include: { location: { only: [:id, :name, :address] } })
    end

    # GET /api/shifts/1
    def show
      render json: @shift.as_json(include: { location: { only: [:id, :name, :address] } })
    end

    # POST /api/shifts
    def create
      @shift = Shift.new(shift_params)

      if @shift.save
        render json: @shift.as_json(include: { location: { only: [:id, :name, :address] } }), status: :created
      else
        render json: @shift.errors, status: :unprocessable_entity
      end
    end

    # PATCH/PUT /api/shifts/1
    def update
      if @shift.update(shift_params)
        render json: @shift.as_json(include: { location: { only: [:id, :name, :address] } })
      else
        render json: @shift.errors, status: :unprocessable_entity
      end
    end

    # DELETE /api/shifts/1
    def destroy
      @shift.destroy!
      head :no_content
    end

    private

    def set_shift
      @shift = Shift.find(params[:id])
    end

    def shift_params
      params.require(:shift).permit(:start_time, :end_time, :location_id)
    end
  end
end

