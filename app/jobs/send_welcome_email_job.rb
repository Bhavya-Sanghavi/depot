class SendWelcomeEmailJob < ApplicationJob
  queue_as :default

  def perform(user)
    UserMailer.with(user: user).welcome.deliver_now
  end
end
