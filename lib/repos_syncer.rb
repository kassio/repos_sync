# frozen_string_literal: true

require_relative "repos_syncer/config"
require_relative "repos_syncer/repository"
require_relative "repos_syncer/job"
require_relative "repos_syncer/screen_updater"

module ReposSyncer
  class Syncer
    def initialize
      @config = Config.parse
    end

    def sync
      benchmark do
        jobs = config.repositories.map do |name, attributes|
          repo = Repository.new(name, attributes)
          Job.start(repo)
        end.sort_by(&:name)

        await(jobs)
      end
    end

    private

    attr_reader :config

    def await(jobs)
      sleep 0.2 until jobs.all?(&:complete?)
    end

    def benchmark
      start_mark = Process.clock_gettime(Process::CLOCK_MONOTONIC)
      yield
      elapsed = Process.clock_gettime(Process::CLOCK_MONOTONIC) - start_mark

      puts "\n󰥔 #{elapsed.ceil(2)}s"
    end
  end

  def self.sync! = Syncer.new.sync
end
