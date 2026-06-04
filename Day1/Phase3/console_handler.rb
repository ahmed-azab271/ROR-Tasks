require_relative "base_handler"
require "time"

class ConsoleHandler < BaseHandler
  def handle(event)
    puts format_event(event)
  end

  private

  def format_event(event)
    "[#{event.timestamp.iso8601}] #{event.type} - #{event.description} (#{event.duration} min)"
  end
end
