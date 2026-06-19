# frozen_string_literal: true

class UserPayload < Spike::Type
  def id         = attribute(:id, _String)
  def first_name = attribute(:first_name, _String)
  def last_name  = attribute(:last_name, _String)
  def email      = attribute(:email, _String)
end
