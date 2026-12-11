class MessagesController < ApplicationController
  before_action :set_message, only: %i[ show edit update destroy ]

  # GET /messages or /messages.json
  def index
    @messages = Message.all
  end

  # GET /messages/1 or /messages/1.json
  def show
  end

  # GET /messages/new
  def new
    @message = Message.new
  end

  # GET /messages/1/edit
  def edit
  end

  # POST /campaigns/1/messages or /campaigns/1/messages.json
  # A chat line or a dice command. The chat panel sends it with fetch and gets JSON back;
  # the new line reaches everyone's chat through the broadcast in Message.
  def create
    @campaign = Campaign.find(params.expect(:campaign_id))
    seat = @campaign.seat_for(current_user)
    body = message_params.fetch(:body, "").strip

    @message = @campaign.messages.build(member: seat)

    if DiceRoller.command?(body)
      begin
        result = DiceRoller.new(stats: seat.keeper? ? {} : seat.stat_values).roll(body)
      rescue DiceRoller::Error => error
        return respond_with_error(error.message)
      end

      @message.kind = :roll
      @message.body = "#{@message.speaker_name} #{result.summary}"
      @message.build_dice_roll(result.to_h.slice(:expression, :skill_name, :target_value, :total, :breakdown, :outcome))
    else
      @message.kind = seat.keeper? ? :narration : :speech
      @message.body = body
    end

    if @message.save
      # A Sanity check against the character sheet lowers the sheet's SAN
      seat.update(san: result.new_san) if result&.san_from_sheet && result.new_san != seat.san

      respond_to do |format|
        format.html { redirect_back_or_to @campaign }
        format.json { render json: { ok: true, id: @message.id }, status: :created }
      end
    else
      respond_with_error(@message.errors.full_messages.to_sentence)
    end
  end

  # PATCH/PUT /messages/1 or /messages/1.json
  def update
    respond_to do |format|
      if @message.update(message_params)
        format.html { redirect_to @message, notice: "Message was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: @message }
      else
        format.html { render :edit, status: :unprocessable_content }
        format.json { render json: @message.errors, status: :unprocessable_content }
      end
    end
  end

  # DELETE /messages/1 or /messages/1.json
  def destroy
    @message.destroy!

    respond_to do |format|
      format.html { redirect_to messages_path, notice: "Message was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_message
      @message = Message.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    def message_params
      params.expect(message: [ :body ])
    end

    def respond_with_error(text)
      respond_to do |format|
        format.html { redirect_back_or_to @campaign, alert: text }
        format.json { render json: { ok: false, error: text }, status: :unprocessable_content }
      end
    end
end
