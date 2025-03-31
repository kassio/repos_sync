# frozen_string_literal: true

require "tty-spinner"

module ReposSyncer
  class Spinner
    private attr_reader :name

    def initialize(name)
      @name = name
    end

    def run_on_top(&block)
      run_job(root_spinner.top_spinner, &block)
    end

    def run_on_child(title, &block)
      title
        .then { |label| spinner_label(label) }
        .then { |label| root_spinner.register(label) }
        .then { |spinner| run_job(spinner, &block) }
    end

    def stop
      root_spinner.stop
    end

    private

    def run_job(spinner)
      spinner.start
      yield
    rescue StandardError => e
      spinner.error("(#{e.message})")
    else
      spinner.success
    end

    def root_spinner
      @root_spinner ||= TTY::Spinner::Multi.new(
        spinner_label(name),
        success_mark: "\e[32m#{TTY::Spinner::TICK}\e[0m",
        error_mark: "\e[31m#{TTY::Spinner::CROSS}\e[0m",
        format: :dots,
        style: {
          top: "",
          middle: "   ",
          bottom: "   "
        }
      ).tap(&:auto_spin)
    end

    def spinner_label(title)
      ":spinner #{title}"
    end
  end
end
