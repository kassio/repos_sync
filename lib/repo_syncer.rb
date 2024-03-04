# frozen_string_literal: true

require_relative 'repo_syncer/config'
require_relative 'repo_syncer/repository'
require_relative 'repo_syncer/sync_job'
require 'tty/cursor'

module RepoSyncer
  class Orchestrator
    def initialize
      @jobs = []
      @cursor = TTY::Cursor
    end

    def sync!
      Config.parse.repositories.each do |name, attributes|
        @jobs << SyncJob.new(Repository.new(name, attributes)).tap(&:start)
      end

      jobs.sort_by!(&:name)

      log_status
      until jobs.all?(&:complete?)
        sleep 0.2
        clear_screen
        log_status
      end

      clear_screen
      log_status
    end

    private

    attr_reader :jobs, :cursor

    def log_status
      puts jobs.map(&:status).join
    end

    def save_cursor
      print cursor.save
    end

    def clear_screen
      print cursor.restore
      print cursor.clear_screen_down
    end
  end

  def self.sync!
    Orchestrator.new.sync!
  end
end
