class ScenesController < ApplicationController
  MAX_DRAWING_BYTES = 500_000
  MAX_SHAPES = 2_000

  before_action :set_scene, only: %i[ show edit update destroy make_current map_editor map_drawing ]
  before_action :set_campaign, only: %i[ new create ]

  # GET /scenes or /scenes.json
  def index
    @scenes = Scene.all
  end

  # GET /scenes/1 or /scenes/1.json
  # The table: the map with clue pins, the selected clue, and who's here
  def show
    @campaign = @scene.campaign
    @seat = @campaign.seat_for(current_user)
    @scenes = @campaign.scenes.in_order
    @seats = @campaign.members.includes(:user, avatar_attachment: :blob).seating_order

    @clues =
      if @seat.keeper?
        @scene.clues.includes({ clue_reveals: :member }, { image_upload_attachment: :blob }).order(:created_at)
      else
        @seat.revealed_clues.where(scene: @scene).includes(image_upload_attachment: :blob).order(:created_at)
      end

    @investigators = @campaign.investigators.order(:created_at)
    @selected_clue_id = params[:clue].to_i
    @clue_panel = @seat.clue_panel
    @messages = Message.chat_history(@campaign)
    @tokens_by_member = @scene.tokens.index_by(&:member_id)
  end

  # GET /campaigns/1/scenes/new
  def new
    @scene = @campaign.scenes.build
  end

  # GET /scenes/1/edit
  def edit
  end

  # POST /campaigns/1/scenes or /campaigns/1/scenes.json
  def create
    @scene = @campaign.scenes.build(scene_params)

    respond_to do |format|
      if @scene.save
        format.html { redirect_to @scene, notice: "Scene added. Click the map to place clues." }
        format.json { render :show, status: :created, location: @scene }
      else
        format.html { render :new, status: :unprocessable_content }
        format.json { render json: @scene.errors, status: :unprocessable_content }
      end
    end
  end

  # PATCH/PUT /scenes/1 or /scenes/1.json
  def update
    respond_to do |format|
      if @scene.update(scene_params)
        format.html { redirect_to @scene, notice: "Scene updated.", status: :see_other }
        format.json { render :show, status: :ok, location: @scene }
      else
        format.html { render :edit, status: :unprocessable_content }
        format.json { render json: @scene.errors, status: :unprocessable_content }
      end
    end
  end

  # PATCH /scenes/1/make_current
  # The Keeper moves the whole table to this scene
  def make_current
    @scene.campaign.update!(current_scene: @scene)

    redirect_back_or_to @scene, notice: "#{@scene.title} is now the current scene.", status: :see_other
  end

  # GET /scenes/1/map_editor
  # The Keeper's in-browser map editor (draws on a 1200 x 800 canvas)
  def map_editor
  end

  # PATCH /scenes/1/map_drawing.json
  # The editor sends the drawing as JSON (so it can be edited again later)
  # and a PNG picture of it, which becomes the scene's map.
  def map_drawing
    raw = params.fetch(:drawing_json, "").to_s
    drawing = JSON.parse(raw) rescue nil
    picture = params[:map_png]

    error =
      if raw.bytesize > MAX_DRAWING_BYTES
        "That drawing is too large to save."
      elsif !drawing.is_a?(Hash) || !drawing["shapes"].is_a?(Array) || drawing["shapes"].size > MAX_SHAPES
        "The drawing couldn't be read. Try saving again."
      elsif picture.blank? || picture.content_type != "image/png"
        "The map picture is missing."
      end

    if error.nil?
      @scene.map_drawing = drawing
      @scene.map_upload.attach(io: picture.tempfile, filename: "scene-#{@scene.id}-map.png", content_type: "image/png")
      error = @scene.errors.full_messages.to_sentence unless @scene.save
    end

    if error
      render json: { ok: false, error: error }, status: :unprocessable_content
    else
      render json: { ok: true, redirect_to: scene_path(@scene) }
    end
  end

  # DELETE /scenes/1 or /scenes/1.json
  def destroy
    campaign = @scene.campaign
    @scene.destroy!

    respond_to do |format|
      format.html { redirect_to campaign, notice: "Scene deleted.", status: :see_other }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_scene
      @scene = Scene.find(params.expect(:id))
    end

    def set_campaign
      @campaign = Campaign.find(params.expect(:campaign_id))
    end

    # Only allow a list of trusted parameters through.
    def scene_params
      params.expect(scene: [ :title, :description, :map_url, :map_upload, :remove_map_upload ])
    end
end
