# frozen_string_literal: true

module RepoSyncer
  class Synchroniser
    def self.sync(name, repo)
      new(name, repo).tap(&:sync)
    end

    attr_reader :name, :repo

    def initialize(name, repo)
      @name = name
      @repo = repo
    end

    def sync
      if Dir.exist?(repo.local)
        puts "syncing #{name}"
        system("git -C #{repo.local} pull")
      end
    end
  end
end
