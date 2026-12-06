module Admin
  class BuildingsController < ApplicationController
    before_action :authenticate_user!
    before_action :set_building, only: %i[edit update destroy]

    def index
      authorize Building
      @buildings = policy_scope(Building).ordered
    end

    def new
      @building = Building.new(latitude: 39.6001, longitude: -8.3895)
      authorize @building
    end

    def create
      @building = Building.new(building_params)
      authorize @building

      if @building.save
        redirect_to admin_buildings_path, notice: "Building created successfully."
      else
        render :new, status: :unprocessable_content
      end
    end

    def edit
      authorize @building
    end

    def update
      authorize @building

      if @building.update(building_params)
        redirect_to admin_buildings_path, notice: "Building updated successfully."
      else
        render :edit, status: :unprocessable_content
      end
    end

    def destroy
      authorize @building

      if @building.destroy
        redirect_to admin_buildings_path, notice: "Building removed.", status: :see_other
      else
        redirect_to admin_buildings_path, alert: @building.errors.full_messages.to_sentence, status: :see_other
      end
    end

    private

    def set_building
      @building = Building.find(params[:id])
    end

    def building_params
      params.require(:building).permit(:name, :code, :description, :latitude, :longitude)
    end
  end
end
