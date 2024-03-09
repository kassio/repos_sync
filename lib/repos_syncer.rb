# frozen_string_literal: true

require_relative 'repos_syncer/config'
require_relative 'repos_syncer/repository'
require_relative 'repos_syncer/job'
require_relative 'repos_syncer/screen_updater'
require_relative 'repos_syncer/status_formatter'

module ReposSyncer
  class << self
    def sync!
      config = Config.parse
      formatter = StatusFormatter.new(colors: config.settings[:colors])

      jobs = config.repositories.map do |name, attributes|
        Job
          .new(Repository.new(name, attributes), formatter)
          .tap(&:start)
      end.sort_by(&:name)

      until jobs.all?(&:complete?)
        ScreenUpdater.autoclean do
          log(jobs)
          sleep 0.2
        end
      end

      log(jobs)
    end

    private

    def log(jobs)
      puts jobs.map(&:status).join("\n")
    end
  end
end
