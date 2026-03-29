require "test_helper"

class DemoReportJobTest < ActiveJob::TestCase
  test "writes a report artifact with worker-scoped values" do
    with_clean_demo_artifacts do
      with_env(
        "APP_REGION" => "us-east-1",
        "BANNER_TEXT" => "worker test",
        "DEMO_MODE" => "test",
        "REPORT_KIND" => "volume-backed-report",
        "WORKER_LABEL" => "queue-runner",
        "DEMO_SIGNING_KEY" => "shared-secret",
        "WORKER_MARKER_SECRET" => "worker-secret"
      ) do
        assert_difference -> { DemoArtifact.all.count }, 1 do
          DemoReportJob.perform_now(triggered_by: "test-suite")
        end

        artifact = DemoArtifact.latest

        assert_equal "test-suite", artifact.triggered_by
        assert_equal "volume-backed-report", artifact.worker_env.fetch("REPORT_KIND")
        assert_equal "queue-runner", artifact.worker_env.fetch("WORKER_LABEL")
        assert_equal true, artifact.worker_secrets.fetch("WORKER_MARKER_SECRET").fetch("present")
      end
    end
  end
end
