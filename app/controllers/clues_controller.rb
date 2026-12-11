class CluesController < ApplicationController
  before_action :set_clue, only: %i[ edit update destroy reveal ]

  # GET /clues/1/edit
  def edit
    authorize! @clue
  end

  # POST /scenes/1/clues
  def create
    @scene = Scene.find(params.expect(:scene_id))
    authorize! @scene, to: :update?
    @clue = @scene.clues.build(clue_params)

    respond_to do |format|
      if @clue.save
        @clue.reveal_only_to(@scene.campaign.investigators.ids) if params[:reveal_to_all] == "1"

        format.html { redirect_to scene_path(@scene, clue: @clue), notice: "Clue placed." }
      else
        format.html { redirect_to @scene, alert: @clue.errors.full_messages.to_sentence }
      end
    end
  end

  # PATCH/PUT /clues/1
  def update
    authorize! @clue
    respond_to do |format|
      if @clue.update(clue_params)
        format.html { redirect_to scene_path(@clue.scene, clue: @clue), notice: "Clue updated.", status: :see_other }
      else
        format.html { render :edit, status: :unprocessable_content }
      end
    end
  end

  # PATCH /clues/1/reveal
  # Sets exactly who can see this clue:
  #   mode=all       every investigator
  #   mode=none      hidden from everyone
  #   mode=selected  the checked member_ids
  def reveal
    authorize! @clue
    investigator_ids = @clue.campaign.investigators.ids

    wanted_ids =
      case params[:mode]
      when "all" then investigator_ids
      when "none" then []
      else params.fetch(:member_ids, []).map(&:to_i) & investigator_ids
      end

    @clue.reveal_only_to(wanted_ids)

    redirect_to scene_path(@clue.scene, clue: @clue), notice: reveal_notice(wanted_ids, investigator_ids), status: :see_other
  end

  # DELETE /clues/1
  def destroy
    authorize! @clue
    scene = @clue.scene
    @clue.destroy!

    respond_to do |format|
      format.html { redirect_to scene, notice: "Clue deleted.", status: :see_other }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_clue
      @clue = Clue.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    def clue_params
      params.expect(clue: [ :title, :description, :image_url, :image_upload, :remove_image_upload, :x_percent, :y_percent ])
    end

    def reveal_notice(wanted_ids, investigator_ids)
      if wanted_ids.empty?
        "\"#{@clue.title}\" is hidden from everyone."
      elsif wanted_ids.sort == investigator_ids.sort
        "\"#{@clue.title}\" is revealed to everyone."
      else
        "\"#{@clue.title}\" is revealed to #{Member.where(id: wanted_ids).pluck(:character_name).to_sentence}."
      end
    end
end
