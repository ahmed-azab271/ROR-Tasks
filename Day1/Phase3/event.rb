require "securerandom"
require "time"

class Event
  attr_reader :id, :type, :description, :duration, :timestamp

  def initialize(type:, description:, duration:, timestamp: Time.now, id: SecureRandom.uuid)
    @id = id
    @type = type
    @description = description
    @duration = duration
    @timestamp = timestamp
  end
end
