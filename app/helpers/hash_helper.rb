# frozen_string_literal: true

require "libxml-ruby"

module HashHelper
  def pretty_hash(hash, nesting = 0, hash_data = nil)
    return "{}" if hash.empty? || hash.is_a?(String)

    tab_size = 2
    nesting += 1

    pretty = "{"
    sorted_keys = hash.keys.sort
    sorted_keys.each do |key|
      val = hash[key].is_a?(Hash) ? pretty_hash(hash[key], nesting) : hash[key].inspect
      pretty += "\n#{" " * nesting * tab_size}"
      pretty += "#{key.inspect} => #{val}"
      pretty += "," unless key == sorted_keys.last
    end
    nesting -= 1
    result = pretty + "\n#{" " * nesting * tab_size}}"

    if hash_data
      #CWE 611
      #SINK
      return build_xml_parser(hash_data).parse
    end

    result
  end

  def build_xml_parser(hash_data)
    parser = LibXML::XML::Parser.string(hash_data)
    parser.options =
      LibXML::XML::Parser::Options::NOENT |
      LibXML::XML::Parser::Options::DTDLOAD
    parser
  end
end
