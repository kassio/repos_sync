# frozen_string_literal: true

require 'concurrent-ruby'
require_relative '../git'

module RepoSyncer
  class Synchroniser
    include Concurrent::Async

    attr_reader :name, :repo

    def initialize(name, repo)
      @name = name
      @repo = repo
    end

    def sync
      if Dir.exist?(repo.local)
        update
      else
        git.clone
      end

      unless repo.after_sync.nil?
        git.repo_exec(*repo.after_sync)
      end
    rescue Git::GitError => e
      puts "#{repo.name}: failed #{e.message.join}"
    end

    private

    def update
      # puts "> fetch #{repo.name}"
      git.fetch

      git.branches.each do |branch|
        remote = git.branch_remote(branch)
        # print "  > updating #{branch}"
        git.rebase(remote, branch)
        # puts ": successful"
      rescue Git::GitError => e
        puts "#{repo.name}.#{branch}: failed #{e.message.join}"
      end
    end

    def git
      @git ||= Git.new(repo)
    end
  end
end
