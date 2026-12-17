module Admin
  class ReportsController < BaseController
    DEFAULT_REPORT_DURATION = 5
    def index
      if params[:from].present? && params[:to].present?
        begin
          @orders = Order.by_date(Date.parse(params[:from]), Date.parse(params[:to]))
        rescue  Date::Error
          flash[:alert] = 'Invalid date provided'
          @orders = Order.none
        end
      else
        @orders = Order.by_date(DEFAULT_REPORT_DURATION.days.ago.to_date, Date.current)
      end
    end
  end
end
