class FrontendController < ApplicationController
  def index
    file_path = Rails.root.join('public/index.html')
    if file_path.exist?
      send_file file_path, type: 'text/html', disposition: 'inline'
    else
      render plain: 'Frontend not built. Please run: cd shiftflow-ui-main && npm run build:dev', status: :not_found
    end
  end
end