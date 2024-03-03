# frozen_string_literal: true

require 'concurrent-ruby'

module RepoSyncer
  class SyncJob
    class Async
      include Concurrent::Async

      def initialize(repo)
        @repo = repo
      end

      def start
        @repo.clone_or_update
      end
    end

    PENDING = " 🕰️ "
    COMPLETE = " ✅"

    attr_reader :repo, :worker, :work

    def initialize(repo)
      @repo = repo
      @worker = Async.new(repo)
    end

    def name
      repo.name
    end

    def start
      @work = worker.async.start
      work.add_observer(self, :update)
    end

    def complete?
      work.complete?
    end

    def to_s
      "#{emoji} #{name}: #{state}"
    end

    def update(_, msg, *_args)
      @state = msg&.first&.split("\n")&.join
    end

    private

    def state
      return "updated" if complete?

      @state || "working"
    end

    def emoji
      complete? ? COMPLETE : PENDING
    end
  end
end
