# frozen_string_literal: true

require 'json'

module RepoSyncer
  class Config
    Settings = Struct.new(:colors, :after_sync, keyword_init: true)

    class Repository
      attr_reader :name, :local, :remote, :after_sync

      def initialize(name, config)
        @name = name.to_s
        @local = config[:local].gsub('$HOME', Dir.home).gsub('${HOME}', Dir.home)
        @remote = config[:remote]
        @after_sync = config[:afterSync]
      end
    end

    def self.parse!
      new.tap(&:parse!)
    end

    attr_reader :repositories, :settings

    def initialize
      @settings = Settings.new
      @repositories = {}
    end

    def parse!
      config_files.flatten.each do |file|
        next unless File.exist?(file)

        config = JSON.parse(File.read(file), symbolize_names: true)

        load_settings(config)
        load_repositories(config)
      end
    end

    private

    def load_settings(config)
      settings.color = config[:settings][:color] if config[:settings]&.key?(:color)
      settings.after_sync = config[:settings][:afterSync] if config[:settings]&.key?(:afterSync)
    end

    def load_repositories(config)
      @repositories.merge!(config[:repositories]&.each_with_object({}) do |(name, repo), list|
        list[name] = Repository.new(name, repo)
      end)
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
