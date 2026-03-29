class ReportsController < ApplicationController
  def create
    DemoReportJob.perform_later(triggered_by: "dashboard")

    redirect_to root_path, notice: "Queued a worker report. Refresh in a moment to see the mounted artifact."
  end
end
