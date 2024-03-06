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

    STATUS_ICONS = {
      pending: "⏸️",
      updating: "▶️",
      failed: "‼️",
      completed: "✅"
    }.freeze

    attr_reader :repo, :worker, :work

    def initialize(repo)
      @repo = repo
      @worker = AsyncJob.new(repo)
    end

    def name = repo.name
    def complete? = work.complete?

    def start
      @work = worker.async.start
    end

    def status
      header = status_format(repo.status)
      branches_status = branch_status&.join("\n")

      [header, branches_status].join("\n").chomp
    end

    private

    def branch_status
      repo.status[:branches].values&.sort_by { |b| b[:name] }&.map do |branch_status|
        "  #{status_format(branch_status)}"
      end
    end

    def status_format(data)
      msg = "#{STATUS_ICONS[data[:status]]} #{data[:name]}"
      msg = "#{msg}: #{data[:message]}" unless data[:message].strip.empty?
      msg
    end
  end
end
