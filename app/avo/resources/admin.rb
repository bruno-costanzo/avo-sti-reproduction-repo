class Avo::Resources::Admin < Avo::BaseResource
  # Tried this as a solution but it didn't work
  # self.model_class = ::Admin

  def fields
    field :id, as: :id
    field :email, as: :text
    field :type, as: :text
    field :notifications, as: :has_many
  end
end
