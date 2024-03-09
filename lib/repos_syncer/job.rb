# frozen_string_literal: true

require 'concurrent-ruby'

module ReposSyncer
  class Job
    class AsyncJob
      include Concurrent::Async

      def initialize(repo)
        @repo = repo
      end

      def start
        @repo.clone_or_update
      end
    end
    private_constant :AsyncJob

    def initialize(repo, formatter)
      @repo = repo
      @formatter = formatter
      @worker = AsyncJob.new(repo)
    end

    def name = repo.name
    def complete? = work.complete?

    def start
      @work = worker.async.start
    end

    def status
      [
        formatter.format(repo.status),
        formatter.format_multiple(repo.status[:branches].values)
      ].join("\n").chomp
    end

    private

    attr_reader :repo, :worker, :work, :formatter
  end
end
