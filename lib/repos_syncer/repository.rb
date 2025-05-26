# frozen_string_literal: true

require_relative "git"
require "tty-spinner"

module ReposSyncer
  class Repository
    attr_reader :name,
      :local,
      :remote,
      :after_sync_cmd

    def initialize(name, attributes)
      @name = name.to_s
      @local = attributes.fetch(:local).gsub("$HOME", Dir.home).gsub("${HOME}", Dir.home)
      @remote = attributes.fetch(:remote)
      @after_sync_cmd = attributes.fetch(:afterSync, nil)
    end

    def sync
      clone_repo
      update_local
      after_sync
    end

    private

    def clone_repo
      return if Dir.exist?(local)

      run("cloning") { git.clone }
    end

    def update_local
      git.fetch
      git.branches.each do |branch|
        run(branch) do
          remote = git.branch_remote(branch)
          git.rebase(remote, branch)
        end
      end
    end

    def after_sync
      return if after_sync_cmd.nil?

      run("after sync") { git.repo_exec(*after_sync_cmd) }
    end

    def run(title)
      spinner = root_spinner.register(spinner_label(title))
      spinner.run do
        yield
      rescue Git::GitError => e
        spinner.error(e.message)
      else
        spinner.success
      end
    end

    def root_spinner
      @root_spinner ||= TTY::Spinner::Multi.new(
        spinner_label(name),
        success_mark: "\e[32m#{TTY::Spinner::TICK}\e[0m",
        error_mark: "\e[31m#{TTY::Spinner::CROSS}\e[0m",
        format: :dots
      ).tap(&:auto_spin)
    end

    def spinner_label(title)
      ":spinner #{title}"
    end

    def git
      @git ||= Git.new(self)
    end
  end
end
