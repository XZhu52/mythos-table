class AiController < ApplicationController
  # GET /ai_settings
  # The key itself lives only in this browser (localStorage)
  def settings
  end

  # POST /ai/test
  # A tiny request that proves the key, provider, and model work
  def test
    client = build_client
    result = client.generate_json(
      system: "You check that an API connection works.",
      prompt: "Reply with ok set to true.",
      schema: { "type" => "object", "properties" => { "ok" => { "type" => "boolean" } }, "required" => [ "ok" ], "additionalProperties" => false }
    )

    render json: { ok: result["ok"] == true, model: client.model }
  rescue AiClient::Error => error
    render json: { ok: false, error: error.message }, status: :unprocessable_content
  end

  # POST /scenes/1/clue_suggestions
  # Suggested scene description and clues from pasted scenario text (nothing is saved)
  def clue_suggestions
    scene = Scene.find(params.expect(:scene_id))
    authorize! scene, to: :update?
    suggestions = ClueAssistant.new(build_client).suggest(scene_title: scene.title, scenario_text: params.fetch(:scenario_text, ""))

    render json: { ok: true }.merge(suggestions)
  rescue AiClient::Error => error
    render json: { ok: false, error: error.message }, status: :unprocessable_content
  end

  private

  # The key arrives in a header so it never shows up in URLs or logs
  def build_client
    AiClient.build(provider: params.fetch(:provider, ""), model: params.fetch(:model, ""), api_key: request.headers["X-AI-Key"].to_s)
  end
end
