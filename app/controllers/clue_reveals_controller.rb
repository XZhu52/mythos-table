class ClueRevealsController < ApplicationController
  before_action :set_clue_reveal, only: %i[ show edit update destroy ]

  # GET /clue_reveals or /clue_reveals.json
  def index
    @clue_reveals = ClueReveal.all
  end

  # GET /clue_reveals/1 or /clue_reveals/1.json
  def show
  end

  # GET /clue_reveals/new
  def new
    @clue_reveal = ClueReveal.new
  end

  # GET /clue_reveals/1/edit
  def edit
  end

  # POST /clue_reveals or /clue_reveals.json
  def create
    @clue_reveal = ClueReveal.new(clue_reveal_params)

    respond_to do |format|
      if @clue_reveal.save
        format.html { redirect_to @clue_reveal, notice: "Clue reveal was successfully created." }
        format.json { render :show, status: :created, location: @clue_reveal }
      else
        format.html { render :new, status: :unprocessable_content }
        format.json { render json: @clue_reveal.errors, status: :unprocessable_content }
      end
    end
  end

  # PATCH/PUT /clue_reveals/1 or /clue_reveals/1.json
  def update
    respond_to do |format|
      if @clue_reveal.update(clue_reveal_params)
        format.html { redirect_to @clue_reveal, notice: "Clue reveal was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: @clue_reveal }
      else
        format.html { render :edit, status: :unprocessable_content }
        format.json { render json: @clue_reveal.errors, status: :unprocessable_content }
      end
    end
  end

  # DELETE /clue_reveals/1 or /clue_reveals/1.json
  def destroy
    @clue_reveal.destroy!

    respond_to do |format|
      format.html { redirect_to clue_reveals_path, notice: "Clue reveal was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_clue_reveal
      @clue_reveal = ClueReveal.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    def clue_reveal_params
      params.expect(clue_reveal: [ :clue_id, :member_id ])
    end
end
