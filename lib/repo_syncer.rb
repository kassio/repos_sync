# frozen_string_literal: true

require_relative 'repo_syncer/config'
require_relative 'repo_syncer/synchroniser'

module RepoSyncer
  Job = Struct.new(:name, :job) do
    def pending?
      job.pending?
    end
  end

  def self.sync!
    config = Config.parse!
    jobs = config.repositories.map do |name, repo|
      Job.new(name, Synchroniser.new(name, repo).async.sync)
    end

    while jobs.any? { |job| job.pending? } do
      puts "awaiting for: #{jobs.filter { |job| job.pending? }.map(&:name).join(", ")}"
      sleep 2
    end
  end
end
