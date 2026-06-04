require_relative "event"
require_relative "event_router"
require_relative "console_handler"
require_relative "file_handler"
require_relative "html_dashboard_handler"
require "time"

DASHBOARD_FILE = "dashboard.html"

MENU_TEXT = <<~MENU
  \nLifeTrack CLI
  1. Log Work
  2. Log Study
  3. Log Exercise
  4. Log Meal
  5. Show Dashboard
  6. Exit
MENU

router = EventRouter.new
router.register_handler(ConsoleHandler.new)
router.register_handler(FileHandler.new)
router.register_handler(HtmlDashboardHandler.new)

def prompt(message)
  print message
  gets&.chomp
end

def create_event(type, description, duration)
  Event.new(type: type, description: description, duration: duration)
end

def valid_duration?(input)
  Integer(input) > 0
rescue ArgumentError, TypeError
  false
end

def show_dashboard
  if File.exist?(DASHBOARD_FILE)
    puts "\nThe dashboard is available at: #{File.expand_path(DASHBOARD_FILE)}"
    open_dashboard_file
  else
    puts "Dashboard not found yet. Log an event first to generate dashboard.html."
  end
end

def open_dashboard_file
  command = case RUBY_PLATFORM
            when /mswin|mingw|cygwin/
              %Q[start "" "#{DASHBOARD_FILE}"]
            when /darwin/
              %Q[open "#{DASHBOARD_FILE}"]
            else
              %Q[xdg-open "#{DASHBOARD_FILE}"]
            end

  system(command)
end

loop do
  puts MENU_TEXT
  choice = prompt("Choose an option: ")

  case choice
  when "1"
    type = "Work"
  when "2"
    type = "Study"
  when "3"
    type = "Exercise"
  when "4"
    type = "Meal"
  when "5"
    show_dashboard
    next
  when "6"
    puts "Exiting LifeTrack."
    break
  else
    puts "Please choose a valid option between 1 and 6."
    next
  end

  description = prompt("Enter a short description: ")
  duration_input = prompt("Enter duration in minutes: ")

  if description.nil? || description.strip.empty?
    puts "Description cannot be empty."
    next
  end

  unless valid_duration?(duration_input)
    puts "Duration must be a positive integer."
    next
  end

  event = create_event(type, description.strip, duration_input.to_i)
  router.dispatch(event)
  puts "Event logged successfully."
end
