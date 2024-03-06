# frozen_string_literal: true

require 'json'

module ReposSyncer
  class Config
    def self.parse
      new.tap(&:parse)
    end

    def initialize
      @config = {
        settings: { colors: true },
        repositories: {}
      }
    end

    def parse
      config_files.flatten.each do |file|
        next unless File.exist?(file)

        config = JSON.parse(File.read(file), symbolize_names: true)

        load_settings(config)
        load_repositories(config)
      end
    end

    def settings
      @config[:settings]
    end

    def repositories
      @config[:repositories]
    end

    private

    def load_settings(config)
      settings[:colors] = config[:settings][:colors] if config[:settings]&.key?(:colors)
      settings[:after_sync] = config[:settings][:afterSync] if config[:settings]&.key?(:afterSync)
    end

    def load_repositories(config)
      repositories.merge!(config.fetch(:repositories, {}))
    end

    def config_files
      [
        ENV.fetch('GSINK_CONFIG_PATH', nil)&.split(':'),
        File.join(File.join(Dir.home, '.config'), 'repos.json'),
        ENV.fetch('XDG_CONFIG_HOME', nil).then do |path|
          File.join(path, 'repos.json') unless path.nil?
        end
      ]
    end
  end
end
