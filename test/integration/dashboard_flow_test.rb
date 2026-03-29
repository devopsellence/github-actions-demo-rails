require "test_helper"

class DashboardFlowTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  setup do
    clear_enqueued_jobs
    clear_performed_jobs
  end

  test "shows current runtime data and mounted artifacts" do
    with_clean_demo_artifacts do
      with_env(
        "APP_REGION" => "ca-central-1",
        "BANNER_TEXT" => "public demo via GitHub Actions",
        "DEMO_MODE" => "github",
        "REPORT_KIND" => "nightly",
        "WORKER_LABEL" => "worker-a",
        "DEMO_SIGNING_KEY" => "shared-secret",
        "WORKER_MARKER_SECRET" => "worker-secret"
      ) do
        DemoArtifact.write!(triggered_by: "test")

        get root_path

        assert_response :success
        assert_includes response.body, "github-actions-demo-rails"
        assert_includes response.body, "ca-central-1"
        assert_includes response.body, "worker-a"
        assert_includes response.body, "storage/demo/reports"
      end
    end
  end

  test "queues a worker report from the dashboard" do
    assert_enqueued_with(job: DemoReportJob) do
      post reports_path
    end

    assert_redirected_to root_path
  end
end
