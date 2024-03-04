# frozen_string_literal: true

require_relative 'git'

module RepoSyncer
  class Repository
    INITIAL_STATUS = { name: "", status: :updating, message: "" }.freeze

    attr_reader :name, :local, :remote, :after_sync, :status

    def initialize(name, attributes)
      @name = name.to_s
      @local = attributes[:local].gsub('$HOME', Dir.home).gsub('${HOME}', Dir.home)
      @remote = attributes[:remote]
      @after_sync = attributes[:afterSync]
      @status = INITIAL_STATUS.merge(name: name, status: :updating, branches: {})
    end

    def clone_or_update
      if Dir.exist?(local)
        update
      else
        git.clone
      end

      call_after_sync

      status.merge!(status: :completed)
    rescue Git::GitError => e
      status.merge!(status: :failed, message: e.message.join)
    end

    def branches
      @branches ||= git.branches
    end

    private

    def update
      branches.each { |branch| status[:branches][branch] = INITIAL_STATUS.merge(name: branch) }

      git.fetch

      branches.each { |branch| update_branch(branch) }
    rescue StandardError => e
      status.merge!(status: :failed, message: e.message.join)
    end

    def update_branch(branch)
      status[:branches][branch].merge!(status: :updating)
      git.branch_remote(branch).then do |remote|
        git.rebase(remote, branch)
      end
      status[:branches][branch].merge!(status: :completed)
    rescue Git::GitError => e
      status[:branches][branch].merge!(status: :failed, message: e.message.join)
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
