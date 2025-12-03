class Avo::Resources::Viewer < Avo::BaseResource
  self.model_class = ::Viewer
  # self.includes = []
  # self.attachments = []
  # self.search = {
  #   query: -> { query.ransack(id_eq: q, m: "or").result(distinct: false) }
  # }

  def fields
    field :id, as: :id
    field :email, as: :text
    field :type, as: :text
    field :notifications, as: :has_many
  end
end
