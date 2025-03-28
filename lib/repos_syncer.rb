# frozen_string_literal: true

require_relative "repos_syncer/config"
require_relative "repos_syncer/repository"

module ReposSyncer
  class Syncer
    class Job
      private attr_reader :repo, :thread

      def initialize(repo)
        @repo = repo
        @thread = Thread.new { repo.sync }
      end

      def name = repo.name
      def join = thread.join
    end

    def initialize
      @config = Config.parse
    end

    def sync
      started_at = timestamp
      config
        .repositories
        .map { |name, attributes| Repository.new(name, attributes) }
        .map { |repo| Job.new(repo) }
        .each(&:join)
        .sort_by(&:name)

      puts "\n󰥔 #{(timestamp - started_at).ceil(2)}s"
    end

    private

    attr_reader :config

    def timestamp
      Process.clock_gettime(Process::CLOCK_MONOTONIC)
    end
  end

  def self.sync! = Syncer.new.sync
end
