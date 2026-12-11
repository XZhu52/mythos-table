class MembersController < ApplicationController
  before_action :set_member, only: %i[ edit update destroy ]

  # GET /join
  def new
    @member = Member.new
  end

  # GET /members/1/edit
  def edit
    authorize! @member
  end

  # POST /join
  def create
    @member = Member.new(member_params)
    @member.user = current_user
    @member.role = :investigator
    @member.campaign = Campaign.find_by(invite_code: params.fetch(:invite_code, "").strip.upcase)

    if @member.campaign.nil?
      @member.errors.add(:base, "No campaign has the invite code \"#{params[:invite_code].to_s.strip.upcase}\"")
      render :new, status: :unprocessable_content
      return
    end

    existing_seat = @member.campaign.seat_for(current_user)

    if existing_seat.present?
      redirect_to existing_seat.campaign, notice: "You're already in #{existing_seat.campaign.title}."
      return
    end

    respond_to do |format|
      if @member.save
        Message.post_system(@member.campaign, "#{@member.character_name} joined the table.")
        format.html { redirect_to @member.campaign, notice: "Welcome to #{@member.campaign.title}, #{@member.character_name}." }
      else
        format.html { render :new, status: :unprocessable_content }
      end
    end
  end

  # PATCH/PUT /members/1
  # A player edits their own character; the Keeper can edit any investigator (to lower HP or SAN in play)
  def update
    authorize! @member
    respond_to do |format|
      if @member.update(member_params)
        format.html { redirect_back_or_to @member.campaign, notice: "#{@member.display_name} updated.", status: :see_other }
      else
        format.html { render :edit, status: :unprocessable_content }
      end
    end
  end

  # DELETE /members/1
  # A player leaves, or the Keeper removes a player
  def destroy
    authorize! @member
    campaign = @member.campaign
    @member.destroy!
    Message.post_system(campaign, "#{@member.character_name} left the table.")

    respond_to do |format|
      if @member.user == current_user
        format.html { redirect_to campaigns_path, notice: "You left #{campaign.title}.", status: :see_other }
      else
        format.html { redirect_to campaign, notice: "#{@member.character_name} left the table.", status: :see_other }
      end
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_member
      @member = Member.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    # The Keeper's seat only changes its portrait; the name comes from the Keeper's account.
    def member_params
      fields = [ :avatar, :remove_avatar ]
      fields += [ :character_name ] + Member::SHEET_FIELDS unless @member&.keeper?
      params.expect(member: fields)
    end
end
