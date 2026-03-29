class DashboardController < ApplicationController
  def show
    @web_snapshot = DemoRuntime.web_snapshot
    @artifacts = DemoArtifact.all
    @latest_artifact = @artifacts.first
  end
end
