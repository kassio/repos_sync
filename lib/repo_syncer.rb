# frozen_string_literal: true

require_relative 'jobs'
require_relative 'repo_syncer/config'
require_relative 'repo_syncer/synchroniser'

module RepoSyncer
  def self.sync!
    config = Config.parse!

    config.repositories.each_with_object(Jobs.new) do |(name, repo), list|
      list.add(name, Synchroniser.new(name, repo).async.sync)
    end.await
  end
end
