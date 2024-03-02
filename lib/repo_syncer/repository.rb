# frozen_string_literal: true

require_relative 'git'

module RepoSyncer
  class Repository
    attr_reader :name, :local, :remote, :after_sync

    def initialize(name, attributes)
      @name = name.to_s
      @local = attributes[:local].gsub('$HOME', Dir.home).gsub('${HOME}', Dir.home)
      @remote = attributes[:remote]
      @after_sync = attributes[:afterSync]
    end

    def clone_or_update
      if Dir.exist?(local)
        update
      else
        git.clone
      end

      unless after_sync.nil?
        git.repo_exec(*after_sync)
      end
    rescue Git::GitError => e
      puts "#{name}: failed #{e.message.join}"
    end

    def branches
      @branches ||= git.branches
    end

    private

    def update
      git.fetch

      branches.each do |branch|
        remote = git.branch_remote(branch)
        git.rebase(remote, branch)
      rescue Git::GitError => e
        puts "#{name}.#{branch}: failed #{e.message.join}"
      end
    end

    def git
      @git ||= Git.new(self)
    end
  end
end
