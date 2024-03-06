# frozen_string_literal: true

require_relative 'repos_syncer/config'
require_relative 'repos_syncer/repository'
require_relative 'repos_syncer/job'
require_relative 'repos_syncer/screen_updater'

module ReposSyncer
  class << self
    def sync!
      jobs = []

      Config.parse.repositories.each do |name, attributes|
        jobs << Job.new(Repository.new(name, attributes)).tap(&:start)
      end

      jobs.sort_by!(&:name)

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
