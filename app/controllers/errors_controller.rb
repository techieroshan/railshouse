class ErrorsController < ApplicationController
  def not_found
    set_meta_tags(
      title: "Page Not Found (404)",
      description: "The page you are looking for could not be found on RailsHouse.",
      noindex: true,
      nofollow: true
    )

    respond_to do |format|
      format.html { render status: :not_found }
      format.any  { head :not_found }
    end
  end
end
