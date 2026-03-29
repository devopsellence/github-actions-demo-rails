require "json"
require "securerandom"

class DemoArtifact
  class << self
    def all
      ensure_root!
      artifact_paths.sort.reverse.map { |path| new(path) }
    end

    def latest
      all.first
    end

    def find(id)
      path = root.join("#{safe_id(id)}.json")
      return unless path.file?

      new(path)
    end

    def purge!
      FileUtils.rm_rf(root)
    end

    def write!(triggered_by:)
      ensure_root!

      artifact = new(root.join("#{next_id}.json"))
      artifact.write_payload!(
        "generated_at" => Time.current.utc.iso8601,
        "triggered_by" => triggered_by,
        "shared_volume" => "/rails/storage",
        "relative_path" => artifact.relative_path,
        "worker" => DemoRuntime.worker_snapshot
      )
      artifact
    end

    def root
      Rails.root.join("storage/demo/reports")
    end

    private
      def artifact_paths
        Dir[root.join("*.json")].map { |path| Pathname(path) }
      end

      def ensure_root!
        FileUtils.mkdir_p(root)
      end

      def next_id
        "report-#{Time.current.utc.strftime("%Y%m%d-%H%M%S")}-#{SecureRandom.hex(4)}"
      end

      def safe_id(id)
        value = id.to_s.strip
        raise ArgumentError, "invalid artifact id" if value.blank? || value.include?("/") || value.include?("\\")

        value
      end
  end

  attr_reader :path

  def initialize(path)
    @path = Pathname(path)
  end

  def id
    path.basename(".json").to_s
  end

  def filename
    path.basename.to_s
  end

  def generated_at
    Time.zone.parse(payload.fetch("generated_at"))
  end

  def payload
    @payload ||= JSON.parse(path.read)
  end

  def pretty_payload
    JSON.pretty_generate(payload)
  end

  def relative_path
    path.relative_path_from(Rails.root).to_s
  end

  def triggered_by
    payload.fetch("triggered_by")
  end

  def worker_env
    payload.fetch("worker").fetch("env")
  end

  def worker_secrets
    payload.fetch("worker").fetch("secrets")
  end

  def write_payload!(value)
    path.write(JSON.pretty_generate(value))
  end
end
