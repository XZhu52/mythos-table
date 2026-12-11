class TokensController < ApplicationController
  before_action :set_token, only: %i[ destroy ]

  # POST /scenes/1/tokens.json
  # Place or move an investigator's token on a scene map (sent with fetch while dragging)
  def create
    @scene = Scene.find(params.expect(:scene_id))
    member = @scene.campaign.investigators.find(token_params[:member_id])
    @token = @scene.tokens.find_or_initialize_by(member: member)
    authorize! @token

    respond_to do |format|
      if @token.update(token_params.slice(:x_percent, :y_percent))
        format.json { render json: { ok: true, id: @token.id }, status: :ok }
      else
        format.json { render json: { ok: false, error: @token.errors.full_messages.to_sentence }, status: :unprocessable_content }
      end
    end
  end

  # DELETE /tokens/1 or /tokens/1.json
  # Takes the token off the map, back to the tray
  def destroy
    authorize! @token
    @token.destroy!

    respond_to do |format|
      format.html { redirect_to @token.scene, status: :see_other }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_token
      @token = Token.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    def token_params
      params.expect(token: [ :member_id, :x_percent, :y_percent ])
    end
end
