class BaseHandler
  def handle(event)
    raise NotImplementedError, "You must implement the handle method"
  end
end
