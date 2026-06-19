# frozen_string_literal: true

class UserListPayload < Spike::Type
  def limit       = attribute(:limit, _Integer)
  def offset      = attribute(:offset, _Integer)
  def search_term = attribute(:search_term, _String?)
  def total       = attribute(:total, _Integer)
  def results     = attribute(:results, _Array(UserPayload))
end
