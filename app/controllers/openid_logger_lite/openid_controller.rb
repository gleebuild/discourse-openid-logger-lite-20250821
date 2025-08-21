# frozen_string_literal: true
require_dependency "application_controller"
require "fileutils"

module OpenidLoggerLite
  class Writer
    def self.file_path
      Rails.root.join("public", "openid.txt")
    end

    def self.append_line(tag, request)
      begin
        FileUtils.mkdir_p(File.dirname(file_path)) rescue nil
        line = {
          ts: Time.now.utc.iso8601,
          tag: tag,
          ip: request&.remote_ip,
          ua: request&.user_agent.to_s,
          path: request&.fullpath.to_s
        }.to_json
        File.open(file_path, "a") { |f| f.puts(line) }
      rescue => e
        Rails.logger.warn("[openid_logger_lite] append_error: #{e.class}: #{e.message}")
      end
    end
  end

  class OpenidController < ::ApplicationController
    skip_before_action :check_xhr, only: [:show]

    def show
      Writer.append_line("ROUTE_HIT", request)
      fp = Writer.file_path
      content = ""
      begin
        content = File.exist?(fp) ? File.read(fp) : ""
      rescue => e
        content = "read_error: #{e.class}: #{e.message}"
      end
      render plain: content, content_type: "text/plain; charset=utf-8"
    end
  end
end
