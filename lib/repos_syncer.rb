# frozen_string_literal: true

require_relative 'repos_syncer/config'
require_relative 'repos_syncer/repository'
require_relative 'repos_syncer/job'
require_relative 'repos_syncer/screen_updater'
require_relative 'repos_syncer/status_formatter'

module ReposSyncer
  class Syncer
    def initialize
      @config = Config.parse
      @formatter = StatusFormatter.new(colors: config.settings[:colors])
    end

    def sync
      benchmark do
        config
          .repositories
          .then(&method(:start_jobs))
          .sort_by(&:name)
          .then(&method(:await))
          .then(&method(:log))
      end
    end

    private

    attr_reader :config, :formatter

    def start_jobs(attributes)
      attributes.map do |name, attributes|
        Repository
          .new(name, attributes)
          .then { |repo| Job.new(repo, formatter).tap(&:start) }
      end
    end

    def await(jobs)
      ScreenUpdater.autoclean -> { jobs.all?(&:complete?) } do
        log(jobs)
        sleep 0.2
      end

      jobs
    end

    def benchmark
      start_mark = Process.clock_gettime(Process::CLOCK_MONOTONIC)
      yield
      elapsed = Process.clock_gettime(Process::CLOCK_MONOTONIC) - start_mark

      puts "\n󰥔 #{elapsed.ceil(2)}s"
    end

    def log(jobs)
      puts jobs.map(&:status).join("\n")
    end
  end

  def self.sync! = Syncer.new.sync
end
