# frozen_string_literal: true

class QueryParams < Spike::Type
  def limit       = attribute(:limit, _Integer)
  def offset      = attribute(:offset, _Integer)
  def search_term = attribute(:search_term, _String?)
end
