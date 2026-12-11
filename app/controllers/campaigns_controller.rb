class CampaignsController < ApplicationController
  before_action :set_campaign, only: %i[ show edit update destroy clues ]
  before_action :set_seat, only: %i[ show clues ]

  # GET /campaigns or /campaigns.json
  def index
    # Only campaigns I run or have joined (the Keeper has a seat too)
    @seats = current_user.members.includes(campaign: { current_scene: { map_upload_attachment: :blob } }).order(created_at: :desc)
    @campaign = Campaign.new
  end

  # GET /campaigns/1 or /campaigns/1.json
  def show
    @seats = @campaign.members.includes(:user, avatar_attachment: :blob).seating_order
    @scenes = @campaign.scenes.in_order
    @clue_panel = @seat.clue_panel
    @messages = Message.chat_history(@campaign)
  end

  # GET /campaigns/1/clues
  def clues
    @clue_panel = @seat.clue_panel
  end

  # GET /campaigns/new
  def new
    @campaign = Campaign.new
  end

  # GET /campaigns/1/edit
  def edit
    @scenes = @campaign.scenes.in_order
  end

  # POST /campaigns or /campaigns.json
  def create
    @campaign = Campaign.new(campaign_params)
    # Whoever creates the campaign is its Keeper; the invite code is generated
    @campaign.keeper = current_user

    respond_to do |format|
      if @campaign.save
        format.html { redirect_to @campaign, notice: "Campaign created. Share the invite code #{@campaign.invite_code} with your players." }
        format.json { render :show, status: :created, location: @campaign }
      else
        format.html { render :new, status: :unprocessable_content }
        format.json { render json: @campaign.errors, status: :unprocessable_content }
      end
    end
  end

  # PATCH/PUT /campaigns/1 or /campaigns/1.json
  def update
    respond_to do |format|
      if @campaign.update(campaign_params)
        format.html { redirect_to @campaign, notice: "Campaign updated.", status: :see_other }
        format.json { render :show, status: :ok, location: @campaign }
      else
        @scenes = @campaign.scenes.in_order
        format.html { render :edit, status: :unprocessable_content }
        format.json { render json: @campaign.errors, status: :unprocessable_content }
      end
    end
  end

  # DELETE /campaigns/1 or /campaigns/1.json
  def destroy
    @campaign.destroy!

    respond_to do |format|
      format.html { redirect_to campaigns_path, notice: "Campaign deleted.", status: :see_other }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_campaign
      @campaign = Campaign.find(params.expect(:id))
    end

    # The signed-in user's seat at this table
    def set_seat
      @seat = @campaign.seat_for(current_user)
    end

    # Only allow a list of trusted parameters through.
    def campaign_params
      params.expect(campaign: [ :title, :description, :status, :current_scene_id ])
    end
end
