class ArtifactsController < ApplicationController
  def show
    artifact = DemoArtifact.find(params[:id])
    raise ActiveRecord::RecordNotFound if artifact.blank?

    send_data artifact.pretty_payload, filename: artifact.filename, type: "application/json", disposition: "attachment"
  end
end
