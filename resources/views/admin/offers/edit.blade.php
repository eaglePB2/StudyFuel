<!-- Edit Offer modal content -->
<div id="edit-modal" class="modal fade" tabindex="-1" role="dialog" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-body">
                <div class="auth-brand text-center mt-2 mb-4 position-relative top-0">
                    <span><img src="{{ asset('images/logo.png') }}" height="128px"></span>
                </div>

                <form class="ps-3 pe-3" action="/edit" method="post" enctype="multipart/form-data">

                    <!-- ID (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="edit_offer_id" class="form-label">Offer ID:</label>
                        <input type="text" id="edit_offer_id" name="edit_offer_id" class="form-control" disabled>
                    </div>

                    <!-- Active Start -->
                    <div class="mb-3">
                        <label for="edit_active_start" class="form-label">Active Start:</label>
                        <input type="date" id="edit_active_start" name="edit_active_start" class="form-control"
                            required>
                    </div>

                    <!-- Active End -->
                    <div class="mb-3">
                        <label for="edit_active_end" class="form-label">Active End:</label>
                        <input type="date" id="edit_active_end" name="edit_active_end" class="form-control" required>
                    </div>

                    <!-- Description -->
                    <div class="mb-3">
                        <label for="edit_description" class="form-label">Description:</label>
                        <textarea class="form-control" id="edit_description" name="edit_description" required placeholder="Offer details"></textarea>
                    </div>

                    <!-- Discount -->
                    <div class="mb-3">
                        <label for="edit_discount" class="form-label">Discount:</label>
                        <input class="form-control" type="text" id="edit_discount" name="edit_discount" required
                            placeholder="10%">
                    </div>

                    <!-- Created (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="edit_offer_created" class="form-label">Created Date:</label>
                        <input type="text" id="edit_offer_created" name="edit_offer_created" class="form-control"
                            disabled>
                    </div>

                    <!-- Modified (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="edit_offer_modified" class="form-label">Last Modified:</label>
                        <input type="text" id="edit_offer_modified" name="edit_offer_modified" class="form-control"
                            disabled>
                    </div>

                    <div class="mb-3 text-center">
                        <button class="btn btn-primary" type="submit">Update Offer</button>
                    </div>

                </form>


            </div>
        </div><!-- /.modal-content -->
    </div><!-- /.modal-dialog -->
</div><!-- /.modal -->
