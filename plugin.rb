# frozen_string_literal: true
# name: discourse-openid-logger-lite-20250821
# about: Append to /public/openid.txt and serve it at /openid.txt; also write one line on homepage GET
# version: 0.1.0
# authors: GleeBuild + ChatGPT
# required_version: 3.0.0

enabled_site_setting :openid_logger_lite_enabled

after_initialize do
  module ::OpenidLoggerLite; end

  class ::OpenidLoggerLite::Engine < ::Rails::Engine
    engine_name "openid_logger_lite"
    isolate_namespace OpenidLoggerLite
  end

  OpenidLoggerLite::Engine.routes.draw do
    get "/openid.txt" => "openid#show", :defaults => { format: :text }
  end

  Discourse::Application.routes.append do
    mount ::OpenidLoggerLite::Engine, at: "/"
  end

  # very small before_action: write on homepage GET (regardless of UA)
  add_to_class(:application_controller, :openid_logger_home_hook) do
    def openid_logger_home_hook
      return unless SiteSetting.openid_logger_lite_enabled
      return unless request.get?
      return if request.xhr?
      path = request.path.to_s
      return unless path == "/" || path == ""
      ::OpenidLoggerLite::Writer.append_line("HOME_HIT", request)
    end
  end
  ApplicationController.prepend_before_action :openid_logger_home_hook
end
