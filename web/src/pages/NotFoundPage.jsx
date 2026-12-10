import { Link } from 'react-router-dom';

export default function NotFoundPage() {
  return (
    <>
      <h1>Page not found</h1>
      <p>
        <Link className="action-link" to="/">Back to the dashboard</Link>
      </p>
    </>
  );
}
