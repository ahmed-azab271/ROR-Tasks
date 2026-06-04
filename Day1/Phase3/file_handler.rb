require_relative "base_handler"
require "json"
require "time"

class FileHandler < BaseHandler
  LOG_FILE = "lifetrack.log"

  def handle(event)
    File.open(LOG_FILE, "a:utf-8") do |file|
      file.puts(event_to_json(event))
    end
  end

  private

  def event_to_json(event)
    {
      id: event.id,
      type: event.type,
      description: event.description,
      duration: event.duration,
      timestamp: event.timestamp.iso8601
    }.to_json
  end
end
