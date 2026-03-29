module EnvironmentHelpers
  def with_env(overrides)
    previous = {}

    overrides.each do |name, value|
      previous[name] = ENV[name]
      ENV[name] = value
    end

    yield
  ensure
    previous.each do |name, value|
      ENV[name] = value
    end
  end
end
