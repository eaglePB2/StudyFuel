<!-- Create Offer modal content -->
<div id="create-modal" class="modal fade" tabindex="-1" role="dialog" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content">
            <div class="modal-body">
                <div class="auth-brand text-center mt-2 mb-4 position-relative top-0">
                    <span><img src="{{ asset('images/logo.png') }}" height="128px"></span>
                </div>

                <form class="ps-3 pe-3" action="/create" method="post" enctype="multipart/form-data">

                    <!-- ID (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="offer_id" class="form-label">Offer ID:</label>
                        <input type="text" id="offer_id" name="offer_id" class="form-control" disabled>
                    </div>

                    <!-- Active Start -->
                    <div class="mb-3">
                        <label for="active_start" class="form-label">Active Start:</label>
                        <input type="date" id="active_start" name="active_start" class="form-control" required>
                    </div>

                    <!-- Active End -->
                    <div class="mb-3">
                        <label for="active_end" class="form-label">Active End:</label>
                        <input type="date" id="active_end" name="active_end" class="form-control" required>
                    </div>

                    <!-- Description -->
                    <div class="mb-3">
                        <label for="description" class="form-label">Description:</label>
                        <textarea class="form-control" id="description" name="description" required
                            placeholder="Offer details"></textarea>
                    </div>

                    <!-- Discount -->
                    <div class="mb-3">
                        <label for="discount" class="form-label">Discount:</label>
                        <input class="form-control" type="text" id="discount" name="discount" required
                            placeholder="10%">
                    </div>

                    <!-- Created (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="offer_created" class="form-label">Created Date:</label>
                        <input type="text" id="offer_created" name="offer_created" class="form-control" disabled>
                    </div>

                    <!-- Modified (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="offer_modified" class="form-label">Last Modified:</label>
                        <input type="text" id="offer_modified" name="offer_modified" class="form-control" disabled>
                    </div>

                    <div class="mb-3 text-center">
                        <button class="btn btn-primary" type="submit">Create Offer</button>
                    </div>

                </form>

            </div>
        </div><!-- /.modal-content -->
    </div><!-- /.modal-dialog -->
</div><!-- /.modal -->
