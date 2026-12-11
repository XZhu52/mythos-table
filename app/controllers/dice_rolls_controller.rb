class DiceRollsController < ApplicationController
  before_action :set_dice_roll, only: %i[ show edit update destroy ]

  # GET /dice_rolls or /dice_rolls.json
  def index
    @dice_rolls = DiceRoll.all
  end

  # GET /dice_rolls/1 or /dice_rolls/1.json
  def show
  end

  # GET /dice_rolls/new
  def new
    @dice_roll = DiceRoll.new
  end

  # GET /dice_rolls/1/edit
  def edit
  end

  # POST /dice_rolls or /dice_rolls.json
  def create
    @dice_roll = DiceRoll.new(dice_roll_params)

    respond_to do |format|
      if @dice_roll.save
        format.html { redirect_to @dice_roll, notice: "Dice roll was successfully created." }
        format.json { render :show, status: :created, location: @dice_roll }
      else
        format.html { render :new, status: :unprocessable_content }
        format.json { render json: @dice_roll.errors, status: :unprocessable_content }
      end
    end
  end

  # PATCH/PUT /dice_rolls/1 or /dice_rolls/1.json
  def update
    respond_to do |format|
      if @dice_roll.update(dice_roll_params)
        format.html { redirect_to @dice_roll, notice: "Dice roll was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: @dice_roll }
      else
        format.html { render :edit, status: :unprocessable_content }
        format.json { render json: @dice_roll.errors, status: :unprocessable_content }
      end
    end
  end

  # DELETE /dice_rolls/1 or /dice_rolls/1.json
  def destroy
    @dice_roll.destroy!

    respond_to do |format|
      format.html { redirect_to dice_rolls_path, notice: "Dice roll was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_dice_roll
      @dice_roll = DiceRoll.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    def dice_roll_params
      params.expect(dice_roll: [ :message_id, :expression, :skill_name, :target_value, :total, :breakdown, :outcome ])
    end
end
