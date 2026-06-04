require_relative "base_handler"
require_relative "event"
require "json"
require "time"

class HtmlDashboardHandler < BaseHandler
  LOG_FILE = "lifetrack.log"
  DASHBOARD_FILE = "dashboard.html"

  def initialize
    @events = load_existing_events
  end

  def handle(event)
    @events << event
    render_dashboard
  end

  private

  def load_existing_events
    return [] unless File.exist?(LOG_FILE)

    File.readlines(LOG_FILE, chomp: true).filter_map do |line|
      next if line.strip.empty?

      data = JSON.parse(line, symbolize_names: true)
      Event.new(
        id: data[:id],
        type: data[:type],
        description: data[:description],
        duration: data[:duration],
        timestamp: Time.iso8601(data[:timestamp])
      )
    rescue JSON::ParserError
      nil
    end
  end

  def render_dashboard
    File.write(DASHBOARD_FILE, build_html, mode: "w:utf-8")
  end

  def build_html
    rows = @events.map do |event|
      <<~ROW
        <tr>
          <td>#{escape_html(event.id)}</td>
          <td>#{escape_html(event.type)}</td>
          <td>#{escape_html(event.description)}</td>
          <td>#{escape_html(event.duration.to_s)}</td>
          <td>#{escape_html(event.timestamp.iso8601)}</td>
        </tr>
      ROW
    end.join("\n")

    <<~HTML
      <!DOCTYPE html>
      <html lang="en">
      <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>LifeTrack Dashboard</title>
        <style>
          body { font-family: Arial, sans-serif; background: #f7f9fc; color: #222; margin: 24px; }
          h1 { color: #1f4e79; }
          table { width: 100%; border-collapse: collapse; margin-top: 16px; }
          th, td { border: 1px solid #d6dce1; padding: 10px 12px; text-align: left; }
          th { background: #1f4e79; color: white; }
          tbody tr:nth-child(even) { background: #eef3f8; }
          p.summary { margin-top: 8px; }
        </style>
      </head>
      <body>
        <h1>LifeTrack Event Dashboard</h1>
        <p class="summary">Total events logged: #{@events.count}</p>
        <table>
          <thead>
            <tr>
              <th>ID</th>
              <th>Type</th>
              <th>Description</th>
              <th>Duration</th>
              <th>Timestamp</th>
            </tr>
          </thead>
          <tbody>
            #{rows}
          </tbody>
        </table>
      </body>
      </html>
    HTML
  end

  def escape_html(text)
    text.to_s.gsub("&", "&amp;")
            .gsub("<", "&lt;")
            .gsub(">", "&gt;")
            .gsub('"', "&quot;")
            .gsub("'", "&#39;")
  end
end
