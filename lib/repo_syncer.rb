# frozen_string_literal: true

require_relative 'repo_syncer/config'
require_relative 'repo_syncer/synchroniser'

module RepoSyncer
  def self.sync!
    config = Config.parse!
    config.repositories.each do |name, repo|
      Synchroniser.sync(name, repo)
    end
  end
end
