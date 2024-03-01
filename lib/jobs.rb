# frozen_string_literal: true

class Jobs
  CSI = "\e["
  PENDING = " 🕰️ "
  COMPLETE = " ✅"

  class Job
    attr_reader :name, :job

    def initialize(name, job)
      job.add_observer(self, :update)
      @job = job
      @name = name
    end

    def complete?
      job.complete?
    end

    def to_s
      "#{emoji} #{name}: #{state}"
    end

    def update(_, msg, *_args)
      @state = msg&.first&.split("\n")&.join
    end

    private

    def state
      return "updated" if complete?

      @state || "working"
    end

    def emoji
      complete? ? COMPLETE : PENDING
    end
  end

  def add(name, ivar)
    @jobs ||= []
    @jobs << Job.new(name, ivar)
    @jobs.sort_by!(&:name)
  end

  def await
    $stdout.write "#{CSI}s"

    until jobs.all?(&:complete?)
      print
      sleep 0.3
    end

    print
  end

  private

  attr_reader :jobs

  def print
    $stdout.write "#{CSI}u"
    puts jobs.map(&:to_s).join("\n")
  end
end
