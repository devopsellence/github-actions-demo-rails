class DemoReportJob < ApplicationJob
  queue_as :default

  def perform(triggered_by:)
    DemoArtifact.write!(triggered_by:)
  end
end
