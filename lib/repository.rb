# frozen_string_literal: true

class Repository
  attr_reader :name, :local, :remote, :after_sync

  def initialize(name, config)
    @name = name.to_s
    @local = config[:local].gsub('$HOME', Dir.home).gsub('${HOME}', Dir.home)
    @remote = config[:remote]
    @after_sync = config[:afterSync]
  end
end
