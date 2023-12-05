<!-- Signup modal content -->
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
                        <label for="id" class="form-label">ID:</label>
                        <input type="text" id="id" name="id" class="form-control" disabled>
                    </div>

                    <!-- Name -->
                    <div class="mb-3">
                        <label for="name" class="form-label">Name:</label>
                        <input class="form-control" type="text" id="name" name="name" required
                            placeholder="Michael Zenaty">
                    </div>

                    <!-- Created (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="created" class="form-label">Created Date:</label>
                        <input type="text" id="created" name="created" class="form-control" disabled>
                    </div>

                    <!-- Modified (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="modified" class="form-label">Last Modified:</label>
                        <input type="text" id="modified" name="modified" class="form-control" disabled>
                    </div>

                    <div class="mb-3 text-center">
                        <button class="btn btn-primary" type="submit">Create</button>
                    </div>

                </form>

            </div>
        </div><!-- /.modal-content -->
    </div><!-- /.modal-dialog -->
</div><!-- /.modal -->
