module DemoArtifactHelpers
  def with_clean_demo_artifacts
    DemoArtifact.purge!
    yield
  ensure
    DemoArtifact.purge!
  end
end
