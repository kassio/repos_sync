# frozen_string_literal: true

require_relative 'repo_syncer/config'
require_relative 'repo_syncer/repository'
require_relative 'repo_syncer/sync_job'

module RepoSyncer
  CSI = "\e["

  class << self
    def sync!
      @jobs ||= []

      Config.parse.repositories.each do |name, attributes|
        job = SyncJob.new(Repository.new(name, attributes))
        job.start
        @jobs << job
      end

      @jobs.sort_by!(&:name)

      save_cursor

      until @jobs.all?(&:complete?)
        log
        sleep 0.3
      end

      log
    end

    private

    def log
      clear_screen
      puts @jobs.map(&:to_s).join("\n")
    end

    def save_cursor = print("#{CSI}s")
    def clear_screen = print("#{CSI}u")
  end
end
