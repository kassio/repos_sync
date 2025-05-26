# frozen_string_literal: true

require "concurrent-ruby"

# Runs the update in a concurrent job
module ReposSyncer
  class Job
    class AsyncJob
      include Concurrent::Async

      def initialize(repo)
        @repo = repo
      end

      def start
        @repo.sync
      end
    end
    private_constant :AsyncJob

    def self.start(repo)
      new(repo).tap(&:start)
    end

    def initialize(repo)
      @repo = repo
      @worker = AsyncJob.new(repo)
    end

    def start
      @work = worker.async.start
    end

    def name = repo.name
    def complete? = work.complete?

    private

    attr_reader :repo, :worker, :work
  end
end
