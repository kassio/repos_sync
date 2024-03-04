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

    STATUS_ICONS = {
      updating: "🔄",
      failed: "‼️",
      completed: "✅"
    }.freeze

    attr_reader :repo, :worker, :work

    def initialize(repo)
      @repo = repo
      @worker = Async.new(repo)
    end

    def name = repo.name
    def complete? = work.complete?

    def start
      @work = worker.async.start
    end

    def status
      header = status_format(repo.status)
      branches_status = branch_status&.map do |branch_status|
        "  #{status_format(branch_status)}"
      end.join("\n")

      <<~STATUS
      #{header}
      #{branches_status}
      STATUS
    end

    private

    def branch_status
      repo.status[:branches].values&.sort_by { |b| b[:name] }
    end

    def status_format(data)
      msg = "#{STATUS_ICONS[data[:status]]} #{data[:name]}"
      msg = "#{msg}: #{data[:message]}" unless data[:message].strip.empty?
      msg
    end
  end
end
