# frozen_string_literal: true

require_relative 'git'

module ReposSyncer
  class Repository
    INITIAL_STATUS = { name: "", status: :pending, message: "" }.freeze

    attr_reader :name, :local, :remote, :after_sync, :status

    def initialize(name, attributes)
      @name = name.to_s
      @local = attributes.fetch(:local).gsub('$HOME', Dir.home).gsub('${HOME}', Dir.home)
      @remote = attributes.fetch(:remote)
      @after_sync = attributes.fetch(:afterSync, nil)
      @status = INITIAL_STATUS.merge(name: name, status: :updating, branches: {})
    end

    def clone_or_update
      status_flow(status) do
        if Dir.exist?(local)
          update
        else
          git.clone
        end

        call_after_sync
      end
    end

    def branches
      @branches ||= git.branches
    end

    private

    def update
      initialize_branches_status

      git.fetch

      branches.each { |branch| update_branch(branch) }
    rescue StandardError => e
      status.merge!(status: :failed, message: e.message.join)
    end

    def update_branch(branch)
      status_flow(status[:branches][branch]) do
        remote = git.branch_remote(branch)
        git.rebase(remote, branch)
      end
    end

    def status_flow(status)
      status.merge!(status: :updating)
      yield
      status.merge!(status: :completed)
    rescue Git::GitError => e
      status.merge!(status: :failed, message: e.message.join)
    end

    def initialize_branches_status
      branches.each do |branch|
        status[:branches][branch] = INITIAL_STATUS.merge(name: branch)
      end
    end

    def call_after_sync
      return if after_sync.nil?

      status.merge!(message: after_sync.join(" "))
      git.repo_exec(*after_sync)
    end

    def git
      @git ||= Git.new(self)
    end
  end
end
