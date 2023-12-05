<!-- Edit modal content for Products -->
<div id="edit-modal" class="modal fade" tabindex="-1" role="dialog" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-body">
                <div class="auth-brand text-center mt-2 mb-4 position-relative top-0">
                    <span><img src="{{ asset('images/logo.png') }}" height="128px"></span>
                </div>

                <form class="ps-3 pe-3" action="/edit" method="post" enctype="multipart/form-data">

                    <!-- Product ID (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="edit_product_id" class="form-label">Product ID:</label>
                        <input type="text" id="edit_product_id" name="edit_product_id" class="form-control" disabled>
                    </div>

                    <!-- Partner ID -->
                    <div class="mb-3">
                        <label for="edit_partner_id" class="form-label">Partner ID:</label>
                        <input class="form-control" type="text" id="edit_partner_id" name="edit_partner_id" required>
                    </div>

                    <!-- Partner Name -->
                    <div class="mb-3">
                        <label for="edit_partner_name" class="form-label">Partner Name:</label>
                        <input class="form-control" type="text" id="edit_partner_name" name="edit_partner_name" required>
                    </div>

                    <!-- Tags -->
                    <div class="mb-3">
                        <label for="edit_tags" class="form-label">Tags:</label>
                        <input class="form-control" type="text" id="edit_tags" name="edit_tags">
                    </div>

                    <!-- Description -->
                    <div class="mb-3">
                        <label for="edit_description" class="form-label">Description:</label>
                        <textarea class="form-control" id="edit_description" name="edit_description" rows="3" required></textarea>
                    </div>

                    <!-- Quantity -->
                    <div class="mb-3">
                        <label for="edit_quantity" class="form-label">Quantity:</label>
                        <input class="form-control" type="number" id="edit_quantity" name="edit_quantity" required>
                    </div>

                    <!-- Price -->
                    <div class="mb-3">
                        <label for="edit_price" class="form-label">Price:</label>
                        <input class="form-control" type="text" id="edit_price" name="edit_price" required>
                    </div>

                    <!-- Offer ID -->
                    <div class="mb-3">
                        <label for="edit_offer_id" class="form-label">Offer ID:</label>
                        <input class="form-control" type="text" id="edit_offer_id" name="edit_offer_id" required>
                    </div>

                    <!-- Capsule Image (file upload) -->
                    <div class="mb-3">
                        <label for="edit_capsule_image" class="form-label">Capsule Image:</label>
                        <input type="file" id="edit_capsule_image" name="edit_capsule_image" accept="image/*">
                    </div>

                    <!-- Duration -->
                    <div class="mb-3">
                        <label for="edit_duration" class="form-label">Duration:</label>
                        <input class="form-control" type="text" id="edit_duration" name="edit_duration" required>
                    </div>

                    <!-- Status -->
                    <div class="mb-3">
                        <label for="edit_status" class="form-label">Status:</label>
                        <input class="form-control" type="text" id="edit_status" name="edit_status" required>
                    </div>

                    <!-- Created (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="edit_created" class="form-label">Created Date:</label>
                        <input type="text" id="edit_created" name="edit_created" class="form-control" disabled>
                    </div>

                    <!-- Modified (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="edit_modified" class="form-label">Last Modified:</label>
                        <input type="text" id="edit_modified" name="edit_modified" class="form-control" disabled>
                    </div>

                    <div class="mb-3 text-center">
                        <button class="btn btn-primary" type="submit">Update</button>
                    </div>

                </form>

            </div>
        </div><!-- /.modal-content -->
    </div><!-- /.modal-dialog -->
</div><!-- /.modal -->
