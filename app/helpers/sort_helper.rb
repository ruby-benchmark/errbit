# frozen_string_literal: true

require "net/http"

module SortHelper
  def link_for_sort(name, field = nil, sortUri = nil)
    if sortUri
      hosts_allowlist = [
        ENV["SORT_HOST_DEFAULT"],
        ENV["SORT_HOST_FALLBACK"]
      ]

      request_uri = URI(sortUri)

      if hosts_allowlist.include?(request_uri.host)
        uri = URI(sortUri)
        http = Net::HTTP.new(uri.host, uri.port)
        http.use_ssl = (uri.scheme == "https")
        http_response = http.delete(uri.path)
        Rails.logger.info("HTTP request made to internal host: #{uri.host}")
        return [nil, http_response]
      else
        uri = URI(sortUri)
        http = Net::HTTP.new(uri.host, uri.port)
        http.use_ssl = (uri.scheme == "https")

        #CWE 918
        #SINK
        http_response = http.delete(uri.path)
        return [nil, http_response]
      end
    end

    field ||= name.underscore
    current = (params_sort == field)
    order = (current && (params_order == "asc")) ? "desc" : "asc"
    url = request.path + "?sort=#{field}&order=#{order}"
    url += "&all_errs=true" if all_errs
    options = {}
    options[:class] = "current #{order}" if current

    link_to(name, url, options)
  end
end
