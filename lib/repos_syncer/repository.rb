# frozen_string_literal: true

require_relative "git"
require_relative "spinner"

module ReposSyncer
  class Repository
    attr_reader :name,
      :local,
      :remote,
      :after_sync_cmd,
      :spinner

    def initialize(name, attributes)
      @name = name.to_s
      @local = attributes.fetch(:local).gsub("$HOME", Dir.home).gsub("${HOME}", Dir.home)
      @remote = attributes.fetch(:remote)
      @after_sync_cmd = attributes.fetch(:afterSync, nil)
      @spinner = Spinner.new(name)
    end

    def sync
      if Dir.exist?(local)
        update_local
        after_sync
      else
        clone_repo
      end
    end

    private

    def clone_repo
      spinner.run_on_child("cloning") { git.clone }
    end

    def update_local
      spinner.run_on_top { git.fetch }
      git.branches.map do |branch|
        spinner.run_on_child(branch) do
          remote = git.branch_remote(branch)
          git.rebase(remote, branch)
        end
      end
    end

    def after_sync
      return spinner.stop if after_sync_cmd.nil?

      spinner.run_on_child("after sync") { git.repo_exec(*after_sync_cmd) }
    end

    def git
      @git ||= Git.new(self)
    end
  end
end
