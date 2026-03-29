require "digest"

class DemoRuntime
  WEB_ENV_KEYS = %w[APP_REGION BANNER_TEXT DEMO_MODE].freeze
  WORKER_ENV_KEYS = %w[REPORT_KIND WORKER_LABEL].freeze
  SHARED_SECRET_KEYS = %w[DEMO_SIGNING_KEY].freeze
  WORKER_SECRET_KEYS = %w[WORKER_MARKER_SECRET].freeze

  DEFAULT_ENV = {
    "APP_REGION" => "local-dev",
    "BANNER_TEXT" => "GitHub-managed runtime config",
    "DEMO_MODE" => "local",
    "REPORT_KIND" => "on-demand",
    "WORKER_LABEL" => "default-worker"
  }.freeze

  class << self
    def web_snapshot
      build_snapshot(
        service_name: "web",
        env_keys: WEB_ENV_KEYS,
        secret_keys: SHARED_SECRET_KEYS
      )
    end

    def worker_snapshot
      build_snapshot(
        service_name: "worker",
        env_keys: WEB_ENV_KEYS + WORKER_ENV_KEYS,
        secret_keys: SHARED_SECRET_KEYS + WORKER_SECRET_KEYS
      )
    end

    private
      def build_snapshot(service_name:, env_keys:, secret_keys:)
        {
          "service_name" => service_name,
          "captured_at" => Time.current.utc.iso8601,
          "env" => env_keys.index_with { |name| env_value(name) },
          "secrets" => secret_keys.index_with { |name| secret_summary(name) }
        }
      end

      def env_value(name)
        ENV.fetch(name, DEFAULT_ENV.fetch(name, "unset"))
      end

      def secret_summary(name)
        value = ENV[name].to_s

        if value.present?
          {
            "present" => true,
            "fingerprint" => Digest::SHA256.hexdigest(value).first(12)
          }
        else
          {
            "present" => false,
            "fingerprint" => nil
          }
        end
      end
  end
end
