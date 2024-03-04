# frozen_string_literal: true

require_relative 'repo_syncer/config'
require_relative 'repo_syncer/repository'
require_relative 'repo_syncer/sync_job'
require_relative 'repo_syncer/screen_updater'

module RepoSyncer
  class << self
    def sync!
      jobs = []

      Config.parse.repositories.each do |name, attributes|
        jobs << SyncJob.new(Repository.new(name, attributes)).tap(&:start)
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
